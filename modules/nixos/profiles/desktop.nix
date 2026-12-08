{ lib, config, ... }:
let
  cfg = config.profiles.desktop;
in
{
  options.profiles.desktop.enable = lib.mkEnableOption "Desktop host profile.";

  config = lib.mkIf cfg.enable {
    time.hardwareClockInLocalTime = true;
    fonts.enableDefaultPackages = true;
    features.services.gnome-keyring.enable = lib.mkDefault true;

    programs = {
      dconf.enable = true;
      nix-ld.enable = true;
      umbriel.enable = true;
    };

    hardware = {
      bluetooth.enable = true;
      keyboard.qmk.enable = true;
      graphics = {
        enable = true;
        enable32Bit = true;
      };
    };

    services = {
      gvfs.enable = true;
      printing.enable = true;
    };
  };
}
