{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake.aspects.gaming._.gamemode = {
    includes = [ aspects.gaming ];

    nixos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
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
                lact = lib.getExe (config.services.lact.package or pkgs.lact);
                mkScript =
                  name: dndState: profile:
                  lib.getExe (
                    pkgs.writeShellScriptBin "gamemode-${name}" ''
                      ${noctalia} msg notification-dnd-set ${dndState} || true
                      ${lib.optionalString config.services.lact.enable "${lact} cli profile set \"${profile}\" || true"}
                    ''
                  );
              in
              {
                start = mkScript "start" "on" "Gaming";
                end = mkScript "end" "off" "Default";
              };
          };
        };
      };
  };
}
