{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake.aspects.utilities._.trash = {
    includes = [ aspects.utilities ];

    homeManager =
      { pkgs, ... }:
      {
        home = {
          packages = [ pkgs.trash-cli ];
          shellAliases.rm = "trash-put";
        };

        systemd.user = {
          services.trash-cleanup = {
            Unit.Description = "Cleanup old Trash files";
            Service = {
              Type = "oneshot";
              ExecStart = "${pkgs.trash-cli}/bin/trash-empty 16";
            };
          };

          timers.trash-cleanup = {
            Unit.Description = "Scheduled Trash cleanup";
            Timer = {
              OnCalendar = "daily";
              Persistent = true;
            };
            Install.WantedBy = [ "timers.target" ];
          };
        };
      };
  };
}
