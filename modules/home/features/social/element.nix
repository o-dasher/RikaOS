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
      package = pkgs.element-desktop.override {
        commandLineArgs = "--password-store=gnome-libsecret";
      };
    };
  };
}
