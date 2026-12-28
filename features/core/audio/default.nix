{ den, ... }:
{
  den.aspects.core.audio.includes = with den.aspects.core.audio; [
    audio
    pamixer
    wireplumber
  ];
}
