{ config, ... }:
let
  inherit (config.rika) modules;
in
{
  flake-file.inputs.nix-gaming = {
    url = "github:fufexan/nix-gaming";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      flake-compat.follows = "git-hooks/flake-compat";
      flake-parts.follows = "flake-parts";
      git-hooks.follows = "git-hooks";
    };
  };

  flake.modules = {
    nixos.gaming =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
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

          gamescope = {
            enable = true;
            capSysNice = false;
            package = pkgs.gamescope.override { enableWsi = true; };
          };

          steam = {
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
        };

        services.ananicy = {
          enable = true;
          package = pkgs.ananicy-cpp;
          rulesProvider = pkgs.ananicy-rules-cachyos;
        };
      };

    homeManager.gaming =
      {
        config,
        pkgs,
        osConfig ? null,
        ...
      }:
      let
        steamPackage = if osConfig != null then osConfig.programs.steam.package else pkgs.steam;
      in
      {
        imports = [
          modules.homeManager.heroic
          modules.homeManager.mangohud
        ];

        home.packages = with pkgs; [
          goverlay
          parsec-bin
          vulkan-tools
        ];

        xdg.autostart.entries = [
          (config.rika.utils.mkAutostartApp {
            pkg = steamPackage;
            args = "-silent";
          })
        ];
      };
  };
}
