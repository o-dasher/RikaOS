{ lib, config, ... }:
let
  cfg = config.features.development.direnv;
in
{
  options.features.development.direnv = {
    enable = lib.mkEnableOption "Direnv.";
    autoPrune = lib.mkEnableOption "Automatic direnv pruning." // {
      default = true;
    };
  };

  config = lib.mkIf cfg.enable {
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    systemd.user = lib.mkIf cfg.autoPrune {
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
}
