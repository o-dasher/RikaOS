{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake.aspects.desktop = {
    includes = [ aspects.services._.gnome-keyring ];

    nixos = {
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

    homeManager.fonts.fontconfig.enable = true;
  };
}
