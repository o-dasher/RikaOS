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

    specialisation.eac.configuration = {
      hardware.xpadneo.enable = lib.mkForce false;
      programs.obs-studio.enableVirtualCamera = lib.mkForce false;
    };
  };
}
