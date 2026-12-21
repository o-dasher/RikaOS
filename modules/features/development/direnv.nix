{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake.aspects.development._.direnv = {
    includes = [ aspects.development ];

    homeManager =
      { config, lib, ... }:
      {
        programs.direnv = {
          enable = true;
          nix-direnv.enable = true;
        };

        systemd.user = {
          services.direnv-prune = {
            Unit.Description = "Prune dead direnv environments";
            Service = {
              Type = "oneshot";
              ExecStart = "${lib.getExe config.programs.direnv.package} prune";
            };
          };

          timers.direnv-prune = {
            Unit.Description = "Scheduled cleanup of dead direnv environments";
            Timer = {
              OnCalendar = "weekly";
              Persistent = true;
            };
            Install.WantedBy = [ "timers.target" ];
          };
        };
      };
  };
}
