{ lib, ... }:
let
  minute = 60;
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
  };
}
