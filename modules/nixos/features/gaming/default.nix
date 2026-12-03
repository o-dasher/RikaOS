{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.features.gaming = {
    steam.enable = lib.mkEnableOption "Steam." // {
      default = true;
    };
    controllers.enable = lib.mkEnableOption "Xbox controller support." // {
      default = true;
    };
    suppressNotifications.enable = lib.mkEnableOption "Notification suppression during gaming." // {
      default = true;
    };
    enable = lib.mkEnableOption "Gaming features.";
  };

  config =
    let
      modCfg = config.features.gaming;
    in
    lib.mkIf modCfg.enable {
      environment.systemPackages = [ pkgs.epic-games-launcher ];

      boot = {
        kernelModules = [ "ntsync" ];
        zswap.enable = true;
      };

      programs = {
        gamemode = {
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
                      ${lib.optionalString modCfg.suppressNotifications.enable "${noctalia} msg notification-dnd-set ${dndState} || true"}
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
        gamescope = {
          enable = true;
          capSysNice = false;
          package = pkgs.gamescope.override { enableWsi = true; };
        };
        steam = lib.mkIf modCfg.steam.enable {
          enable = true;
          remotePlay.openFirewall = true;
          protontricks.enable = true;
          extraCompatPackages = [ pkgs.proton-ge-bin ];
          extraPackages = [ pkgs.pulseaudio ];
          gamescopeSession = {
            enable = true;
            steamArgs = [
              "-console"
              "-tenfoot"
              "-pipewire-dmabuf"
            ];
          };
        };
      };

      hardware = {
        uinput.enable = true;
        opentabletdriver = {
          enable = true;
          daemon.enable = true;
        };
        graphics = {
          extraPackages32 = [ pkgs.pkgsi686Linux.gamescope-wsi ];
          extraPackages = with pkgs; [
            vkbasalt
            gamescope-wsi
          ];
        };
      }
      // lib.optionalAttrs modCfg.controllers.enable {
        xpadneo.enable = true;
      };

      services.ananicy = {
        enable = true;
        package = pkgs.ananicy-cpp;
        rulesProvider = pkgs.ananicy-rules-cachyos;
      };
    };
}
