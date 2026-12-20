{ config, ... }:
let
  inherit (config.rika) modules;
in
{
  flake.modules.nixos.desktop = {
    imports = [ modules.nixos.gnome-keyring ];

    time.hardwareClockInLocalTime = true;
    fonts.enableDefaultPackages = true;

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
