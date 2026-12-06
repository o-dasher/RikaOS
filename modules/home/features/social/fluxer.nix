{
  lib,
  config,
  pkgs,
  ...
}:
let
  modCfg = config.features.social;
  cfg = modCfg.fluxer;
in
{
  options.features.social.fluxer.enable = lib.mkEnableOption "Fluxer.";

  config = lib.mkIf (modCfg.enable && cfg.enable) {
    home.packages = [ pkgs.fluxer-bin ];

    xdg.autostart.entries = [
      (config.rika.utils.mkAutostartApp { pkg = pkgs.fluxer-bin; })
    ];
  };
}
