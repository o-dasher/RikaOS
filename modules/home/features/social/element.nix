{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.features.social.element;
in
{
  options.features.social.element.enable = lib.mkEnableOption "Element.";

  config = lib.mkIf cfg.enable {
    programs.element-desktop = {
      enable = true;
      package = config.rika.utils.wrapPackage {
        pkg = pkgs.element-desktop;
        args = [
          "--add-flags"
          "--password-store=gnome-libsecret"
        ];
      };
    };
  };
}
