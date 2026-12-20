{
  lib,
  config,
  pkgs,
  nixCaches,
  ...
}:
let
  cfg = config.features.nix;
in
{
  options.features.nix = {
    optimise = lib.mkEnableOption "Automatic Nix store optimization." // {
      default = true;
    };
    buildLimits.enable = lib.mkEnableOption "Low-priority Nix daemon scheduling.";
  };

  config = {
    nix = lib.mkMerge [
      {
        package = lib.mkDefault pkgs.lixPackageSets.stable.lix;
        extraOptions = config.rika.utils.nixAccessTokens;
        settings = {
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
      (lib.mkIf cfg.optimise {
        settings.auto-optimise-store = true;
        optimise = {
          automatic = true;
          dates = [ "weekly" ];
        };
      })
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
      flake = "${config.rika.utils.configurationRoot}/private";
      clean = {
        enable = true;
        extraArgs = "--keep 3";
      };
    };
  };
}
