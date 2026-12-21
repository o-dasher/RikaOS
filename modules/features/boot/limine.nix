{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake.aspects.boot._.limine = {
    nixos = {
      key = "rika.boot.limine";
      boot.loader = {
        efi.canTouchEfiVariables = true;
        grub.enable = false;
        systemd-boot.enable = false;
        limine = {
          enable = true;
          maxGenerations = 3;
        };
      };
    };

    _ = {
      secure = {
        includes = [ aspects.boot._.limine ];
        nixos = {
          key = "rika.boot.limine.secure";
          imports = [
            (
              { pkgs, ... }:
              {
                environment.systemPackages = [ pkgs.sbctl ];
                boot.loader.limine.secureBoot.enable = true;
              }
            )
          ];
        };
      };

      # Reference for auto unlocking encrypted drive: https://discourse.nixos.org/t/full-disk-encryption-tpm2/29454
      tpm2 = {
        includes = [ aspects.boot._.limine._.secure ];
        nixos = {
          boot.initrd.systemd.tpm2.enable = true;
          security.tpm2 = {
            enable = true;
            tctiEnvironment.enable = true;
          };
        };
      };
    };
  };
}
