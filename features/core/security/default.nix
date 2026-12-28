{ den, ... }:
{
  den.aspects.core.security.includes = with den.aspects.core.security; [
    auth
    secrets
  ];
}
