{
  config,
  inputs,
  lib,
  ...
}:
let
  cfg = config.features.boot.eac;
in
{
  imports = [ inputs.nix-cachyos-eac.nixosModules.cachyos-eac ];

  options.features.boot.eac.enable =
    lib.mkEnableOption "CachyOS-signed Easy Anti-Cheat Linux v2 boot path.";

  config = lib.mkIf cfg.enable {
    programs.nix-ld.enable = true;

    cachyos-eac = {
      enable = true;
      installerCompatibility.enable = true;
    };

    security.polkit = {
      enable = true;
      enablePkexecWrapper = true;
    };

    boot.loader.limine.extraEntries = ''
      /Fortnite (CachyOS EAC)
        protocol: efi_boot_entry
        entry: CachyOS EAC
    '';

    specialisation.eac.configuration.programs.obs-studio.enableVirtualCamera = lib.mkForce false;

    system.activationScripts.cachyosEacDirectBoot.text = ''
      loader_conf="/boot/loader/loader.conf"
      if [ -f "$loader_conf" ]; then
        if grep -q '^timeout ' "$loader_conf"; then
          sed -i 's/^timeout .*/timeout 0/' "$loader_conf"
        else
          echo 'timeout 0' >> "$loader_conf"
        fi
      fi
    '';
  };
}
