#!/usr/bin/env python3
"""Point AyuGram's saved settings at the local tg-ws-proxy MTProto proxy."""

import hashlib
import os
import stat
import struct
import sys
import tempfile

from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes

TDF_MAGIC = b"TDF$"
SALT_SIZE = 32
PBKDF2_ITERATIONS = 4
PROXY_HOST = "127.0.0.1"
PROXY_PORT = 1443

DBI_APPLICATION_SETTINGS = 0x5E

BLOCK_FIXED_I32 = {
    0x06,  # AutoStart
    0x07,  # StartMinimized
    0x1D,  # SendToMenu
    0x0A,  # SeenTrayTooltip
    0x0C,  # AutoUpdate
    0x0D,  # LastUpdateCheck
    0x58,  # ScalePercent
    0x57,  # PowerSaving
}
BLOCK_QBYTEARRAY = {
    0x60,  # FallbackProductionConfig
    0x5E,  # ApplicationSettings
}
BLOCK_QSTRING = {0x23}  # DialogLastPath
BLOCK_FIXED_SIZE = {
    0x54: 20,  # ThemeKey
    0x61: 16,  # BackgroundKey
    0x55: 8,  # TileBackground
    0x4E: 8,  # LangPackKey
    0x5A: 8,  # LanguagesKey
}


def _xor(left: bytes, right: bytes) -> bytes:
    return bytes(a ^ b for a, b in zip(left, right))


class AES256ECB:
    def __init__(self, key: bytes) -> None:
        self.encryptor = Cipher(algorithms.AES(key), modes.ECB()).encryptor()
        self.decryptor = Cipher(algorithms.AES(key), modes.ECB()).decryptor()

    def encrypt_block(self, block: bytes) -> bytes:
        return self.encryptor.update(block)

    def decrypt_block(self, block: bytes) -> bytes:
        return self.decryptor.update(block)


def aes_key_iv(key256: bytes, msgkey: bytes) -> tuple[bytes, bytes]:
    x = 8
    sha1_a = hashlib.sha1(msgkey + key256[x : x + 32]).digest()
    sha1_b = hashlib.sha1(
        key256[x + 32 : x + 48] + msgkey + key256[x + 48 : x + 64]
    ).digest()
    sha1_c = hashlib.sha1(key256[x + 64 : x + 96] + msgkey).digest()
    sha1_d = hashlib.sha1(msgkey + key256[x + 96 : x + 128]).digest()
    key = sha1_a[:8] + sha1_b[8:20] + sha1_c[4:16]
    iv = sha1_a[8:20] + sha1_b[:8] + sha1_c[16:20] + sha1_d[:8]
    return key, iv


def ige_decrypt(aes: AES256ECB, data: bytes, iv: bytes) -> bytes:
    iv0, iv1 = iv[:16], iv[16:]
    result = bytearray()
    previous_c = b""
    previous_p = b""
    for offset in range(0, len(data), 16):
        block = data[offset : offset + 16]
        if offset == 0:
            plain = _xor(aes.decrypt_block(_xor(block, iv1)), iv0)
        else:
            plain = _xor(aes.decrypt_block(_xor(block, previous_p)), previous_c)
        result += plain
        previous_c = block
        previous_p = plain
    return bytes(result)


def ige_encrypt(aes: AES256ECB, data: bytes, iv: bytes) -> bytes:
    iv0, iv1 = iv[:16], iv[16:]
    result = bytearray()
    previous_c = b""
    previous_p = b""
    for offset in range(0, len(data), 16):
        plain = data[offset : offset + 16]
        if offset == 0:
            cipher = _xor(aes.encrypt_block(_xor(plain, iv0)), iv1)
        else:
            cipher = _xor(aes.encrypt_block(_xor(plain, previous_c)), previous_p)
        result += cipher
        previous_c = cipher
        previous_p = plain
    return bytes(result)


def decrypt_settings(raw: bytes) -> tuple[int, bytes, bytes]:
    if len(raw) < 8 + 16 + 8 or raw[:4] != TDF_MAGIC:
        raise ValueError("not an AyuGram settings file")
    version = struct.unpack_from("<i", raw, 4)[0]
    rest = raw[8:]
    data_all = rest[:-16]
    expected_md5 = hashlib.md5(
        data_all + struct.pack("<i", len(data_all)) + struct.pack("<i", version) + TDF_MAGIC
    ).digest()
    if rest[-16:] != expected_md5:
        raise ValueError("settings checksum mismatch")

    salt_len = struct.unpack_from(">I", data_all, 0)[0]
    if salt_len != SALT_SIZE:
        raise ValueError("unexpected settings salt")
    salt = data_all[4 : 4 + salt_len]
    pos = 4 + salt_len
    encrypted_len = struct.unpack_from(">I", data_all, pos)[0]
    pos += 4
    encrypted = data_all[pos : pos + encrypted_len]
    if len(encrypted) != encrypted_len or encrypted_len <= 16 or encrypted_len % 16:
        raise ValueError("invalid encrypted settings block")

    key256 = hashlib.pbkdf2_hmac("sha1", b"", salt, PBKDF2_ITERATIONS, 256)
    key128 = encrypted[:16]
    key, iv = aes_key_iv(key256, key128)
    aes = AES256ECB(key)
    padded = ige_decrypt(aes, encrypted[16:], iv)
    if hashlib.sha1(padded).digest()[:16] != key128:
        raise ValueError("settings key mismatch (local passcode set?)")

    data_len = struct.unpack_from("<I", padded, 0)[0]
    if data_len < 4 or data_len > len(padded) or len(padded) - data_len >= 16:
        raise ValueError("invalid settings payload size")
    return version, salt, padded[4:data_len]


def encrypt_settings(version: int, salt: bytes, payload: bytes) -> bytes:
    total_len = 4 + len(payload)
    padded = bytearray(struct.pack("<I", total_len) + payload)
    padding = (-len(padded)) % 16
    if padding:
        padded += os.urandom(padding)
    key128 = hashlib.sha1(padded).digest()[:16]
    key256 = hashlib.pbkdf2_hmac("sha1", b"", salt, PBKDF2_ITERATIONS, 256)
    key, iv = aes_key_iv(key256, key128)
    aes = AES256ECB(key)
    encrypted = key128 + ige_encrypt(aes, bytes(padded), iv)
    data_all = _pack_qbytearray(salt) + _pack_qbytearray(encrypted)
    md5 = hashlib.md5(
        data_all + struct.pack("<i", len(data_all)) + struct.pack("<i", version) + TDF_MAGIC
    ).digest()
    return TDF_MAGIC + struct.pack("<i", version) + data_all + md5


def _pack_i32(value: int) -> bytes:
    return struct.pack(">i", value)


def _pack_qbytearray(value: bytes | None) -> bytes:
    if value is None:
        return struct.pack(">I", 0xFFFFFFFF)
    return struct.pack(">I", len(value)) + value


def _pack_qstring(value: str | None) -> bytes:
    if value is None:
        return struct.pack(">I", 0xFFFFFFFF)
    raw = value.encode("utf-16-be")
    return struct.pack(">I", len(raw)) + raw


class Reader:
    def __init__(self, data: bytes) -> None:
        self.data = data
        self.pos = 0

    def take(self, size: int) -> bytes:
        end = self.pos + size
        if end > len(self.data):
            raise ValueError("truncated serialized data")
        result = self.data[self.pos : end]
        self.pos = end
        return result

    def i32(self) -> int:
        return struct.unpack(">i", self.take(4))[0]

    def qbytearray(self) -> bytes | None:
        size = struct.unpack(">I", self.take(4))[0]
        if size == 0xFFFFFFFF:
            return None
        return self.take(size)

    def qstring(self) -> str | None:
        size = struct.unpack(">I", self.take(4))[0]
        if size == 0xFFFFFFFF:
            return None
        raw = self.take(size)
        if size % 2:
            raise ValueError("odd UTF-16 length")
        return raw.decode("utf-16-be")


def parse_blocks(payload: bytes) -> list[tuple[int, bytes]]:
    blocks = []
    pos = 0
    while pos < len(payload):
        if pos + 4 > len(payload):
            raise ValueError("truncated block id")
        block_id = struct.unpack_from(">I", payload, pos)[0]
        pos += 4
        start = pos
        if block_id in BLOCK_FIXED_I32:
            pos += 4
        elif block_id in BLOCK_QBYTEARRAY:
            size = struct.unpack_from(">I", payload, pos)[0]
            if size == 0xFFFFFFFF:
                pos += 4
            else:
                pos += 4 + size
        elif block_id in BLOCK_QSTRING:
            size = struct.unpack_from(">I", payload, pos)[0]
            if size == 0xFFFFFFFF:
                pos += 4
            else:
                pos += 4 + size
        elif block_id in BLOCK_FIXED_SIZE:
            pos += BLOCK_FIXED_SIZE[block_id]
        else:
            raise ValueError(f"unknown settings block 0x{block_id:x}")
        if pos > len(payload):
            raise ValueError("truncated block value")
        blocks.append((block_id, payload[start:pos]))
    return blocks


PROXY_PREFIX_FIELDS = [
    "qbytearray",  # themesAccentColors
    "i32", "i32", "i32", "i32", "i32",  # adaptive..askDownloadPath
    "qstring", "qbytearray",  # downloadPath, downloadPathBookmark
    "i32",  # legacy voice speed
    "i32", "i32", "i32", "i32", "i32", "i32", "i32", "i32",  # notify..autoLock
    "qstring", "qstring",  # legacy call devices
    "i32", "i32", "i32", "i32",  # call volumes/ducking/lastSeen
    "soundOverrides",
    "i32", "i32", "i32", "i32", "i32", "i32",  # sendFilesWay..loopStickers
    "i32", "i32", "i32", "i32", "i32", "i32", "i32",  # emoji..playbackSpeed
    "qbytearray",  # videoPipGeometry
    "u64list",  # dictionariesEnabled
    "i32", "i32", "i32", "i32", "i32", "i32", "i32", "i32", "i32", "i32", "i32", "i32",  # autoDownload..darkMode
    "qstring",  # cameraDeviceId
    "i32", "i32",  # ipRevealWarning, groupCallPushToTalk
    "qbytearray",  # groupCallPushToTalkShortcut
    "qint64",  # groupCallPushToTalkDelay
    "i32", "i32",  # legacy call audio backend, disable calls
    "qbytearray",  # windowPosition
    "recentEmoji",
    "emojiVariants",
    "i32", "i32", "i32",  # old disableOpenGL, old noiseSuppression, workMode
]


def parse_proxy_data(raw: bytes) -> dict:
    reader = Reader(raw)
    result = {
        "type": reader.i32(),
        "host": reader.qstring() or "",
        "port": reader.i32(),
        "user": reader.qstring() or "",
        "password": reader.qstring() or "",
    }
    if reader.pos != len(raw):
        raise ValueError("unexpected proxy data trailing bytes")
    return result


def serialize_proxy_data(proxy: dict) -> bytes:
    return (
        _pack_i32(proxy["type"])
        + _pack_qstring(proxy["host"] or None)
        + _pack_i32(proxy["port"])
        + _pack_qstring(proxy["user"] or None)
        + _pack_qstring(proxy["password"])
    )


def parse_proxy_settings(blob: bytes) -> dict:
    reader = Reader(blob)
    try_ipv6 = reader.i32()
    use_for_calls = reader.i32()
    mode = reader.i32()
    selected = reader.qbytearray()
    list_count = reader.i32()
    if list_count < 0:
        raise ValueError("invalid proxy list size")
    entries = []
    for _ in range(list_count):
        entry = reader.qbytearray()
        if entry is None:
            raise ValueError("invalid proxy entry")
        entries.append(entry)
    tail = blob[reader.pos :]
    return {
        "tryIPv6": try_ipv6,
        "useForCalls": use_for_calls,
        "mode": mode,
        "selected": selected,
        "entries": entries,
        "tail": tail,
    }


def serialize_proxy_settings(settings: dict) -> bytes:
    return (
        _pack_i32(settings["tryIPv6"])
        + _pack_i32(settings["useForCalls"])
        + _pack_i32(settings["mode"])
        + _pack_qbytearray(settings["selected"])
        + _pack_i32(len(settings["entries"]))
        + b"".join(_pack_qbytearray(entry) for entry in settings["entries"])
        + settings["tail"]
    )


def patch_application_settings(app_data: bytes, desired: dict) -> bytes:
    # Parse prefix up to proxy, preserving all preceding fields verbatim.
    r = Reader(app_data)

    def skip_field(kind: str) -> None:
        if kind == "i32":
            r.i32()
        elif kind == "qint64":
            r.take(8)
        elif kind == "qbytearray":
            r.qbytearray()
        elif kind == "qstring":
            r.qstring()
        elif kind == "soundOverrides":
            count = r.i32()
            if count < 0:
                raise ValueError("invalid sound overrides")
            for _ in range(count):
                r.qstring()
                r.qstring()
        elif kind == "u64list":
            count = r.i32()
            if count < 0:
                raise ValueError("invalid dictionaries count")
            r.take(count * 8)
        elif kind == "recentEmoji":
            count = r.i32()
            if count < 0:
                raise ValueError("invalid recent emoji count")
            for _ in range(count):
                r.qstring()
                r.take(2)
        elif kind == "emojiVariants":
            count = r.i32()
            if count < 0:
                raise ValueError("invalid emoji variants count")
            for _ in range(count):
                r.qstring()
                r.take(1)
        else:
            raise ValueError(f"unknown field kind {kind}")

    for field in PROXY_PREFIX_FIELDS:
        skip_field(field)
    prefix = app_data[: r.pos]

    current_proxy = r.qbytearray()
    if current_proxy is None:
        current_proxy = b""
    tail = app_data[r.pos :]

    try:
        current = parse_proxy_settings(current_proxy)
        selected = parse_proxy_data(current["selected"] or b"")
    except ValueError:
        current = None
        selected = None

    desired_proxy = {
        "type": 3,
        "host": desired["host"],
        "port": desired["port"],
        "user": "",
        "password": desired["password"],
    }
    desired_blob = serialize_proxy_data(desired_proxy)
    desired_entry = desired_blob

    def matches(entry: bytes) -> bool:
        try:
            return parse_proxy_data(entry) == desired_proxy
        except ValueError:
            return False

    if (
        current is not None
        and current["mode"] == 1
        and selected == desired_proxy
        and any(matches(entry) for entry in current["entries"])
    ):
        return app_data

    if current is None:
        current = {
            "tryIPv6": 1,
            "useForCalls": 0,
            "mode": 1,
            "selected": desired_entry,
            "entries": [desired_entry],
            "tail": _pack_i32(0) + _pack_i32(0) + _pack_i32(10) + _pack_i32(0),
        }
    else:
        entries = []
        has_desired = False
        for entry in current["entries"]:
            try:
                parsed = parse_proxy_data(entry)
            except ValueError:
                entries.append(entry)
                continue
            if matches(entry):
                if not has_desired:
                    entries.append(desired_entry)
                    has_desired = True
            elif (
                parsed["type"] == 3
                and parsed["host"] == desired["host"]
                and parsed["port"] == desired["port"]
            ):
                continue
            else:
                entries.append(entry)
        if not has_desired:
            entries.append(desired_entry)
        current["mode"] = 1
        current["selected"] = desired_entry
        current["entries"] = entries

    new_blob = serialize_proxy_settings(current)
    new_app_data = prefix + _pack_qbytearray(new_blob) + tail
    return new_app_data


def patch_settings_file(settings_path: str, secret_path: str) -> bool:
    try:
        with open(secret_path, "r", encoding="utf-8") as handle:
            secret = handle.read().strip()
    except OSError:
        return False
    if len(secret) != 32 or any(c not in "0123456789abcdefABCDEF" for c in secret):
        return False

    try:
        with open(settings_path, "rb") as handle:
            raw = handle.read()
    except FileNotFoundError:
        return False

    version, salt, payload = decrypt_settings(raw)
    blocks = parse_blocks(payload)
    new_app = None
    for block_id, value in blocks:
        if block_id != DBI_APPLICATION_SETTINGS:
            continue
        r = Reader(value)
        app_data = r.qbytearray()
        if app_data is None or r.pos != len(value):
            raise ValueError("invalid application settings block")
        patched = patch_application_settings(
            app_data,
            {"host": PROXY_HOST, "port": PROXY_PORT, "password": secret},
        )
        if patched == app_data:
            return False
        new_app = _pack_qbytearray(patched)
        break
    if new_app is None:
        raise ValueError("application settings block not found")

    new_payload = bytearray()
    for block_id, value in blocks:
        new_payload += struct.pack(">I", block_id)
        new_payload += new_app if block_id == DBI_APPLICATION_SETTINGS else value
    new_raw = encrypt_settings(version, salt, bytes(new_payload))
    # Verify the result decrypts to a valid payload before replacing the file.
    check_version, check_salt, check_payload = decrypt_settings(new_raw)
    if check_version != version or check_salt != salt:
        raise ValueError("re-encrypted settings verification failed")
    parse_blocks(check_payload)

    mode = stat.S_IMODE(os.stat(settings_path).st_mode)
    directory = os.path.dirname(settings_path) or "."
    fd, temp_path = tempfile.mkstemp(prefix=".settingss.", dir=directory)
    try:
        with os.fdopen(fd, "wb") as handle:
            handle.write(new_raw)
            handle.flush()
            os.fsync(handle.fileno())
        os.chmod(temp_path, mode)
        os.replace(temp_path, settings_path)
    except BaseException:
        try:
            os.unlink(temp_path)
        except OSError:
            pass
        raise
    return True


def main() -> int:
    if len(sys.argv) != 3:
        print(f"usage: {sys.argv[0]} SETTINGS_PATH SECRET_PATH", file=sys.stderr)
        return 2
    try:
        patch_settings_file(sys.argv[1], sys.argv[2])
    except Exception as error:
        print(f"ayugram proxy patch failed: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
