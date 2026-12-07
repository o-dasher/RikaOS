{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.features.boot.eac;
  eac = pkgs.cachyosKernels;
  esp = config.boot.loader.efi.efiSysMountPoint;
  eac-dir = "${esp}/EFI/cachyos-eac";
  loader-dir = "${esp}/loader";
  coreutil = lib.getExe' pkgs.coreutils;
  install = coreutil "install";
in
{
  imports = [
    inputs.nix-cachyos-kernel.nixosModules.cachyos-eac
    inputs.nix-cachyos-kernel.nixosModules.epic-eac
  ];

  options.features.boot.eac.enable =
    lib.mkEnableOption "CachyOS-signed Easy Anti-Cheat Linux v2 boot path.";

  config = lib.mkIf cfg.enable {
    services.epic-eac.enable = true;

    boot.loader.limine = {
      extraEntries = ''
        /Fortnite (CachyOS EAC)
          protocol: efi_boot_entry
          entry: CachyOS EAC
      '';

      # Deploy the CachyOS-signed systemd-boot + EAC specialisation alongside Limine
      # on both `nixos-rebuild switch` and `nixos-rebuild boot`.
      extraInstallCommands = ''
        spec="$(${coreutil "readlink"} -f "$1/specialisation/eac")"
        if [ ! -d "$spec" ]; then
          echo "cachyos-eac: missing specialisation at $1/specialisation/eac" >&2
          exit 1
        fi
        if [ ! -d "${esp}/EFI" ]; then
          echo "cachyos-eac: ESP not mounted at ${esp}" >&2
          exit 1
        fi
        ${install} -Dm644 "${eac.systemd-boot-cachyos-signed}/systemd-bootx64.efi" "${eac-dir}/systemd-bootx64.efi"
        ${install} -Dm644 "$spec/kernel" "${eac-dir}/vmlinuz"
        ${install} -Dm644 "$spec/initrd" "${eac-dir}/initrd"
        ${coreutil "mkdir"} -p "${loader-dir}/entries"
        printf 'title   CachyOS (EAC)\nlinux   /EFI/cachyos-eac/vmlinuz\ninitrd  /EFI/cachyos-eac/initrd\noptions init=%s/init %s\n' \
          "$spec" "$(${coreutil "cat"} "$spec/kernel-params")" > "${loader-dir}/entries/cachyos-eac.conf"
        printf 'default cachyos-eac.conf\ntimeout 0\n' > "${loader-dir}/loader.conf"
      '';
    };

    specialisation.eac.configuration = {
      cachyos-eac.enable = true;
      features.boot.kernel.enable = lib.mkForce false;
      programs.obs-studio.enableVirtualCamera = lib.mkForce false;
      boot.loader = {
        limine.enable = lib.mkForce false;
        systemd-boot.enable = lib.mkForce true;
      };
    };
  };
}
