{ den, ... }:
{
  den.aspects.core.roles.includes = with den.aspects.core.roles; [
    admin
    networkmanager
  ];
}
