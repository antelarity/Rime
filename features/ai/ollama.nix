{ ... }:
{
  den.aspects.ai.ollama.nixos =
    {
      host,
      lib,
      pkgs,
      ...
    }:
    {
      services.ollama = {
        enable = true;
        package =
          {
            nvidia = pkgs.ollama-cuda;
            amd = pkgs.ollama-rocm;
            none = pkgs.ollama-cpu;
          }
          .${host.gpu};
        environmentVariables = {
          OLLAMA_FLASH_ATTENTION = "1";
          OLLAMA_KEEP_ALIVE = "5m";
          OLLAMA_KV_CACHE_TYPE = "q8_0";
          OLLAMA_MAX_LOADED_MODELS = "1";
          OLLAMA_NO_CLOUD = "1";
        };
      };

      systemd.services.ollama.serviceConfig = {
        Restart = lib.mkDefault "on-failure";
        RestartSec = lib.mkDefault "2s";
        RestartSteps = lib.mkDefault 5;
        RestartMaxDelaySec = lib.mkDefault "1min";
        OOMScoreAdjust = lib.mkDefault 1000;
      };
    };
}
