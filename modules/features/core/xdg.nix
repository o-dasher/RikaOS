{
  flake.aspects.core._.xdg.homeManager =
    { lib, ... }:
    {
      xdg = {
        enable = true;
        mime.enable = true;
        portal.xdgOpenUsePortal = lib.mkDefault true;
        autostart = {
          enable = true;
          readOnly = true;
        };
      };
    };
}
