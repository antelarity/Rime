{ den, inputs, ... }:
{
  den.aspects.desktop.nihil.runtime = {
    includes = [
      den.aspects.desktop.stylix
    ];

    nixos =
      { config, host, lib, ... }:
      let
        userName = host.primaryUser;
        user = host.users.${userName};
      in
      {
        # rime home manager aspects read flake inputs.
        home-manager.extraSpecialArgs = { inherit inputs; };

        imports = [ inputs.nihil.nixosModules.default ];

        # feature defaults merge host facts and the primary user's settings.
        nihil.settings = lib.mkMerge [
          {
            version = 1;
            host.name = config.networking.hostName;
            keyboard.layout = host.keyboardLayout;
            outputs = host.outputs;
            wallpaper = host.wallpaper;
            wallpaperSource = host.wallpaperSource;
            wallpaperMode = host.wallpaperMode;
            ascii.enable = host.asciispace;
            bootSound = host.bootSound;
            user = {
              name = userName;
              fullName = if user.fullName != "" then user.fullName else userName;
            };
            language = user.nihil.settings.language;
            locale = user.nihil.settings.locale;
            timeZone = user.timeZone;
            clipboard = user.nihil.settings.clipboard;
            programs = user.nihil.settings.programs;
            binds = user.nihil.settings.binds;
            nilo = {
              acceleration =
                {
                  nvidia = "cuda";
                  amd = "rocm";
                  none = "cpu";
                }
                .${host.gpu};
              integratedGpu = host.integratedGpu;
            };
            deck = host.deck;
          }
          (lib.optionalAttrs (host.primaryOutput != null) {
            primaryOutput = host.primaryOutput;
          })
        ];

        nihil.nilo = {
          enable = user.nihil.nilo.enable;
          contextLength = user.nihil.nilo.contextLength;
        };
      };

    homeManager =
      { ... }:
      {
        imports = [ inputs.nihil.homeModules.default ];
      };
  };
}
