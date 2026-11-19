{ ... }:
{
  flake.aspects.llama-cpp.nixos = { lib, pkgs, ... }: {
    services.llama-cpp = {
      enable = true;

      # CUDA build. The CUDA toolkit blobs are unfree, but allowUnfree is
      # already on in system/nix.nix, so the override just costs a rebuild.
      package = pkgs.llama-cpp.override { cudaSupport = true; };

      # llama-server CLI. Every knob is a flag the server reads, so there is
      # nothing here that is not passed to the binary.
      settings = {
        host = "127.0.0.1";
        port = 8080;
        hf-repo = "unsloth/Qwen3.6-35B-A3B-GGUF:Q4_K_M";
        # A fixed id: clients address the model by name, so it must not depend on
        # how the server derives one from the repo string.
        alias = "qwen3.6-35b-a3b";
        # 99 = all layers' attention on the GPU. n-cpu-moe keeps the expert
        # tensors of the first N of the 40 layers on the CPU: 28 left 12 expert
        # layers (7.4 GiB) on an 8 GiB card, and cudaMalloc failed. 34 leaves
        # six (~3.3 GiB), which fits with the ~1.3 GiB q8_0 KV cache at 32k and
        # the compute buffers.
        n-gpu-layers = 99;
        n-cpu-moe = 34;
        ctx-size = 32768;
        flash-attn = "on";
        cache-type-k = "q8_0";
        cache-type-v = "q8_0";
        threads = 6;
      };
    };

    # The upstream unit is hardened for CPU inference: CUDA mmaps executable
    # pages, which MemoryDenyWriteExecute forbids, and a DynamicUser is in no
    # group, so the /dev/nvidia* nodes are unreachable without video/render.
    systemd.services.llama-cpp.serviceConfig = {
      MemoryDenyWriteExecute = lib.mkForce false;
      SupplementaryGroups = [ "video" "render" ];
    };
  };
}
