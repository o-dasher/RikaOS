{ config, ... }:
let
  inherit (config.rika) modules;
in
{
  flake.modules.nixos = {
    limine = {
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

    limine-secure =
      { pkgs, ... }:
      {
        imports = [ modules.nixos.limine ];

        environment.systemPackages = [ pkgs.sbctl ];
        boot.loader.limine.secureBoot.enable = true;
      };

    # Reference for auto unlocking encrypted drive: https://discourse.nixos.org/t/full-disk-encryption-tpm2/29454
    limine-tpm2 = {
      imports = [ modules.nixos.limine-secure ];

      boot.initrd.systemd.tpm2.enable = true;
      security.tpm2 = {
        enable = true;
        tctiEnvironment.enable = true;
      };
    };
  };
}
