{
  flake.modules.homeManager.xdg =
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
