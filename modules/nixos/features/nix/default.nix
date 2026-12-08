{
  lib,
  config,
  nixCaches,
  ...
}:
let
  cfg = config.features.nix;
in
{
  options.features.nix.buildLimits.enable = lib.mkEnableOption "Low-priority Nix daemon scheduling.";

  config = {
    nix = lib.mkMerge [
      {
        extraOptions = config.rika.utils.nixAccessTokens;
        optimise = {
          automatic = true;
          dates = [ "weekly" ];
        };
        settings = {
          auto-optimise-store = true;
          min-free = 8 * 1024 * 1024 * 1024; # 8 GiB
          max-free = 32 * 1024 * 1024 * 1024; # 32 GiB
          trusted-users = [ "@wheel" ];
          experimental-features = [
            "flakes"
            "nix-command"
          ];
        }
        // nixCaches;
      }
      (lib.mkIf cfg.buildLimits.enable {
        daemonCPUSchedPolicy = "idle";
        daemonIOSchedClass = "idle";
      })
    ];

    systemd.services.nix-daemon.serviceConfig = lib.mkIf cfg.buildLimits.enable {
      CPUWeight = 10;
      IOWeight = 10;
      OOMScoreAdjust = 500;
    };

    programs.nh = {
      enable = true;
      clean = {
        enable = true;
        extraArgs = "--keep 3";
      };
    };
  };
}
