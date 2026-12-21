{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake.aspects.gaming._.gamescope = {
    includes = [ aspects.gaming ];

    nixos =
      { pkgs, ... }:
      {
        programs.gamescope = {
          enable = true;
          capSysNice = false;
          package = pkgs.gamescope.override { enableWsi = true; };
        };

        hardware.graphics = {
          extraPackages32 = [ pkgs.pkgsi686Linux.gamescope-wsi ];
          extraPackages = with pkgs; [
            vkbasalt
            gamescope-wsi
          ];
        };
      };
  };
}
