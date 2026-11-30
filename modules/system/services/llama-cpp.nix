{ ... }:
{
  den.aspects.llama-cpp.nixos =
    { lib, pkgs, ... }:
    {
      services.llama-cpp = {
        enable = true;
        package = pkgs.llama-cpp.override { cudaSupport = true; };

        settings = {
          host = "127.0.0.1";
          port = 8081;
          hf-repo = "unsloth/Qwen3.6-35B-A3B-GGUF:Q4_K_M";
          alias = "qwen3.6-35b-a3b";

          # 1 slot + no vision projector + 31 CPU MoE layers leaves ~500 MiB VRAM headroom on 8 GiB GPU
          parallel = 1;
          no-mmproj = true;
          n-gpu-layers = 99;
          n-cpu-moe = 31;
          ctx-size = 24576;
          batch-size = 1024;
          ubatch-size = 512;
          flash-attn = "on";
          cache-type-k = "q8_0";
          cache-type-v = "q8_0";
          load-mode = "none";
          threads = 6;
          reasoning-budget = 0;
          sleep-idle-seconds = 300;
        };
      };

      systemd.services = {
        llama-cpp = {
          wantedBy = lib.mkForce [ ];
          unitConfig.StopWhenUnneeded = true;
          serviceConfig = {
            MemoryDenyWriteExecute = lib.mkForce false;
            SupplementaryGroups = [
              "video"
              "render"
            ];
            ExecStartPost = "${pkgs.bash}/bin/bash -c 'u=http://127.0.0.1; until ${pkgs.curl}/bin/curl -sf \"$u:8081/health\" >/dev/null; do kill -0 \"$MAINPID\" 2>/dev/null || exit 1; sleep 0.2; done'";
          };
        };

        llama-cpp-proxy = {
          requiredBy = [ "llama-cpp-proxy.socket" ];
          after = [ "llama-cpp.service" ];
          wants = [ "llama-cpp.service" ];
          serviceConfig = {
            Type = "simple";
            ExecStart = "${pkgs.systemd}/lib/systemd/systemd-socket-proxyd --exit-idle-time=15m 127.0.0.1:8081";
          };
        };
      };

      systemd.sockets.llama-cpp-proxy = {
        listenStreams = [ "127.0.0.1:8080" ];
        wantedBy = [ "sockets.target" ];
      };
    };
}
