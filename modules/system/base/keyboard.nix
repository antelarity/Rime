{ ... }:
{
  # The compositor keeps its own copy in desktop/nihil (nihil.settings.keyboard);
  # both have to agree or the console and the session disagree on the toggle.
  den.aspects.keyboard.nixos = { ... }: {
    services.xserver.xkb = {
      layout = "us,ru";
      variant = "";
      options = "grp:alt_shift_toggle";
    };
  };
}
