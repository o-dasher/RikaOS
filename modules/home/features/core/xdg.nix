{
  lib,
  config,
  ...
}:
let
  cfg = config.features.core.xdg;
in
{
  options.features.core.xdg = {
    enable = lib.mkEnableOption "XDG user directories." // {
      default = true;
    };
    portal.enable = lib.mkEnableOption "XDG desktop portal integration." // {
      default = true;
    };
  };

  config = lib.mkIf cfg.enable {
    xdg = {
      enable = true;
      mime.enable = true;
      portal.xdgOpenUsePortal = lib.mkIf cfg.portal.enable (lib.mkDefault true);
      autostart = {
        enable = true;
        readOnly = true;
      };
    };
  };
}
