{ lib, config, ... }:
let
  cfg = config.profiles.desktop;
in
{
  options.profiles.desktop.enable = lib.mkEnableOption "Desktop host profile.";

  config = lib.mkIf cfg.enable {
    time.hardwareClockInLocalTime = true;
    fonts.enableDefaultPackages = true;
    security.polkit.enable = true;

    programs = {
      dconf.enable = true;
      nix-ld.enable = true;
      seahorse.enable = true;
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
      gnome.gnome-keyring.enable = true;
      gvfs.enable = true;
      printing.enable = true;
    };
  };
}
