{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.features.social.signal;
in
{
  options.features.social.signal.enable = lib.mkEnableOption "Signal.";

  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.signal-desktop ];

    xdg.autostart.entries = [
      (config.rika.utils.mkAutostartApp { pkg = pkgs.signal-desktop; })
    ];
  };
}
