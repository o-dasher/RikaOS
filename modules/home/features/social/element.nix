{
  lib,
  config,
  pkgs,
  ...
}:
let
  modCfg = config.features.social;
  cfg = modCfg.element;
in
{
  options.features.social.element.enable = lib.mkEnableOption "Element.";

  config = lib.mkIf (modCfg.enable && cfg.enable) {
    home.packages = [ pkgs.element-desktop ];
  };
}
