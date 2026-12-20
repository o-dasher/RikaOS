{ config, lib, ... }:
let
  minute = 60;
  inherit (config) rika;
in
{
  options.rika = {
    assets = lib.mkOption {
      type = lib.types.path;
      default = ../../assets;
      readOnly = true;
      description = "Path to the repository assets directory.";
    };

    dotfiles = lib.mkOption {
      type = lib.types.path;
      default = ../../dotfiles;
      readOnly = true;
      description = "Path to the repository dotfiles directory.";
    };

    flakes = lib.mkOption {
      type = lib.types.path;
      default = ../../flakes;
      readOnly = true;
      description = "Path to standalone subflakes directory.";
    };

    configurationRoot = lib.mkOption {
      type = lib.types.str;
      default = "/shared/.config";
      description = "Root directory containing public and private RikaOS repositories.";
    };

    idleTimers = {
      lock = lib.mkOption {
        type = lib.types.ints.unsigned;
        default = 5 * minute;
        description = "Idle timeout in seconds before locking the session.";
      };
      dpms = lib.mkOption {
        type = lib.types.ints.unsigned;
        default = 10 * minute;
        description = "Idle timeout in seconds before powering off displays.";
      };
      suspend = lib.mkOption {
        type = lib.types.ints.unsigned;
        default = 30 * minute;
        description = "Idle timeout in seconds before suspending the system.";
      };
    };

    caches = {
      extra-substituters = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [
          "https://cache.nixos.org"
          "https://nix-community.cachix.org"
          "https://hercules-ci.cachix.org"
          "https://cache.numtide.com"
          "https://cache.lantian.pub/lantian"
        ];
        description = "Binary cache substituter URLs used across NixOS and Home Manager.";
      };
      extra-trusted-public-keys = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [
          "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          "hercules-ci.cachix.org-1:ZZeDl9Va+xe9j+KqdzoBZMFJHVQ42Uu/c/1/KMC5Lw0="
          "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
          "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
        ];
        description = "Trusted public keys corresponding to binary cache substituters.";
      };
    };

    sshKeys = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = {
        rika = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGPAM12J0/Z/otlj0f6p6wvrEGFMGiBtcVb9zD7HjRVp rika@hinamizawa";
        termius_s23 = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA9VIRN6c74eJ76FmffofBrDet+PgNr3le/XgQno+xV6";
      };
      description = "Mapping of named public SSH keys for system and deployment authentication.";
    };

    # TODO: Remove once upstream hercules-ci/flake-parts sets `key` in extras/modules.nix.
    modules = lib.mkOption {
      type = lib.types.lazyAttrsOf (lib.types.lazyAttrsOf lib.types.deferredModule);
      readOnly = true;
      internal = true;
      default = lib.mapAttrs (
        class:
        lib.mapAttrs (
          name: mod: {
            key = "rika.modules.${class}.${name}";
            imports = [ mod ];
          }
        )
      ) config.flake.modules;
      description = "Keyed projection of flake.modules so diamond imports deduplicate cleanly.";
    };
  };

  config.flake.modules.generic.rika-utils =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      mkReadOnly =
        type: description: default:
        lib.mkOption {
          inherit type default description;
          readOnly = true;
        };
    in
    {
      options.rika = {
        hardware = {
          amdgpu = lib.mkEnableOption "AMDGPU hardware capability marker.";
          laptop = lib.mkEnableOption "Laptop hardware capability marker.";
        };

        utils = {
          configurationRoot = lib.mkOption {
            type = lib.types.str;
            default = rika.configurationRoot;
            description = "Root directory containing public and private RikaOS repositories.";
          };

          idleTimers = {
            lock = lib.mkOption {
              type = lib.types.ints.unsigned;
              default = rika.idleTimers.lock;
              description = "Idle timeout in seconds before locking the session.";
            };
            dpms = lib.mkOption {
              type = lib.types.ints.unsigned;
              default = rika.idleTimers.dpms;
              description = "Idle timeout in seconds before powering off displays.";
            };
            suspend = lib.mkOption {
              type = lib.types.ints.unsigned;
              default = rika.idleTimers.suspend;
              description = "Idle timeout in seconds before suspending the system.";
            };
          };

          hasSecrets = mkReadOnly lib.types.bool "Whether Agenix secrets are configured." (
            config.age.secrets != { }
          );

          nixAccessTokens =
            mkReadOnly lib.types.str "Nix extraOptions snippet including decrypted access tokens."
              (
                lib.optionalString (config.age.secrets ? nix-access-tokens) ''
                  !include ${config.age.secrets.nix-access-tokens.path}
                ''
              );

          mkAutostartApp =
            mkReadOnly (lib.types.functionTo lib.types.str)
              "Create an XDG autostart desktop entry wrapped with app2unit."
              (
                {
                  pkg,
                  args ? "",
                }:
                let
                  pkgName = lib.getName pkg;
                  desktopItem = pkgs.makeDesktopItem {
                    name = pkgName;
                    desktopName = pkgName;
                    exec = "${lib.getExe pkgs.app2unit} -- ${lib.getExe pkg}${
                      lib.optionalString (args != "") " ${args}"
                    }";
                    terminal = false;
                    type = "Application";
                    noDisplay = true;
                  };
                in
                "${desktopItem}/share/applications/${pkgName}.desktop"
              );

          wrapPackage =
            mkReadOnly (lib.types.functionTo lib.types.package)
              "Wrap package binaries with makeWrapper arguments via symlinkJoin."
              (
                {
                  pkg,
                  args ? [ ],
                  bins ? [ (pkg.meta.mainProgram or (lib.getName pkg)) ],
                  name ? pkg.name,
                }:
                pkgs.symlinkJoin {
                  inherit name;
                  inherit (pkg) meta;
                  paths = [ pkg ];
                  nativeBuildInputs = [ pkgs.makeWrapper ];
                  postBuild = lib.concatMapStringsSep "\n" (
                    bin: "wrapProgram \"$out/bin/${bin}\" ${lib.escapeShellArgs args}"
                  ) bins;
                }
              );
        };
      };
    };
}
