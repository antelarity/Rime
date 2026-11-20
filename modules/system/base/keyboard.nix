{ ... }:
{
  # The compositor keeps its own copy in desktop/shell/niri.nix; both have to agree or
  # the console and the session disagree on the toggle.
  flake.aspects.keyboard.nixos = { ... }: {
    services.xserver.xkb = {
      layout = "us,ru";
      variant = "";
      options = "grp:alt_shift_toggle";
    };
  };
}
