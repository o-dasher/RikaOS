{
  lib,
  config,
  pkgs,
  osConfig ? null,
  ...
}:
let
  cfg = config.profiles.gaming;
  steamPackage = if osConfig != null then osConfig.programs.steam.package else pkgs.steam;
in
{
  options.profiles.gaming.enable = lib.mkEnableOption "Gaming profile.";

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      goverlay
      parsec-bin
      vulkan-tools
    ];

    xdg.autostart.entries = [
      (config.rika.utils.mkAutostartApp {
        pkg = steamPackage;
        args = "-silent";
      })
    ];

    features.gaming = {
      heroic.enable = lib.mkDefault true;
      mangohud.enable = lib.mkDefault true;
    };
  };
}
