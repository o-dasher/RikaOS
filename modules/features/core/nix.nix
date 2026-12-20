{ config, ... }:
let
  inherit (config) rika;
in
{
  flake.modules = {
    nixos = {
      nix =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        {
          nix = {
            package = lib.mkDefault pkgs.lixPackageSets.stable.lix;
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
            // rika.caches;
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

      nix-build-limits = {
        nix = {
          daemonCPUSchedPolicy = "idle";
          daemonIOSchedClass = "idle";
        };

        systemd.services.nix-daemon.serviceConfig = {
          CPUWeight = 10;
          IOWeight = 10;
          OOMScoreAdjust = 500;
        };
      };
    };

    homeManager.nix =
      {
        config,
        lib,
        pkgs,
        osConfig ? null,
        ...
      }:
      let
        isStandalone = osConfig == null;
        hasUserTokens = config.age.secrets ? nix-access-tokens;
      in
      lib.mkMerge [
        (lib.mkIf (isStandalone || hasUserTokens) {
          nix = {
            package = lib.mkDefault (
              if isStandalone then pkgs.lixPackageSets.stable.lix else osConfig.nix.package
            );
            extraOptions = config.rika.utils.nixAccessTokens;
            settings = lib.mkIf isStandalone rika.caches;
          };
        })
        (lib.mkIf isStandalone {
          programs = {
            home-manager.enable = true;
            nh = {
              enable = true;
              flake = "${config.rika.utils.configurationRoot}/private";
              clean = {
                enable = true;
                extraArgs = "--keep 4 --keep-since 8d";
              };
            };
          };
        })
      ];
  };
}
