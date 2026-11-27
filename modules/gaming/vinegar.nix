{ ... }:
{
  den.aspects.vinegar.homeManager = { ... }: {
    # Roblox Studio bootstrapper (VinegarHQ), complementing Sober's player.
    # The HM module installs the package and writes config.toml if settings
    # are ever added.
    programs.vinegar.enable = true;
  };
}
