{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.features.social.fluxer;
in
{
  options.features.social.fluxer.enable = lib.mkEnableOption "Fluxer.";

  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.fluxer-bin ];

    xdg.autostart.entries = [
      (config.rika.utils.mkAutostartApp { pkg = pkgs.fluxer-bin; })
    ];
  };
}
