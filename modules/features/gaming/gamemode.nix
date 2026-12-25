{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake.aspects.gaming._.gamemode = {
    includes = [ aspects.gaming ];

    nixos =
      { lib, pkgs, ... }:
      {
        programs.gamemode = {
          enable = true;
          enableRenice = false;
          settings = {
            general = {
              renice = 0;
              ioprio = "off";
              softrealtime = "off";
              desiredgov = "performance";
              disable_splitlock = 1;
              inhibit_screensaver = 1;
            };
            custom =
              let
                noctalia = lib.getExe pkgs.noctalia;
                mkScript =
                  name: dndState:
                  lib.getExe (
                    pkgs.writeShellScriptBin "gamemode-${name}" ''
                      ${noctalia} msg notification-dnd-set ${dndState} || true
                    ''
                  );
              in
              {
                start = mkScript "start" "on";
                end = mkScript "end" "off";
              };
          };
        };
      };
  };
}
