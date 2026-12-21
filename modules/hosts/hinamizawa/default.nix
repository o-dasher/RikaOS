{ config, ... }:
let
  inherit (config) rika;
  inherit (config.flake) aspects;
in
{
  rika.hosts.hinamizawa = {
    stateVersion = "26.05";
    system = "x86_64-linux";
    users = [
      "rika"
      "satoko"
    ];
  };

  flake.aspects.hosts._.hinamizawa = {
    includes = with aspects; [
      boot._.eac
      boot._.hibernation
      boot._.limine._.tpm2

      core._.nix._.build-limits

      desktop
      desktop._.noctalia

      filesystem._.bitlocker
      filesystem._.shared-folders
      filesystem._.steam-library

      gaming._.gamemode
      gaming._.gamescope
      gaming._.steam

      hardware._.amdgpu

      networking._.cloudflare._.dns
      networking._.cloudflare._.warp
      networking._.openssh
      networking._.privacy-ipv6
      networking._.vpn

      services._.openrgb
      services._.transmission

      virtualization
    ];

    nixos =
      { config, lib, ... }:
      {
        imports = [ ./_hardware.nix ];

        stylix.image = rika.assets + "/Wallpapers/lain.jpg";
        users.groups.users.members = [ "transmission" ];

        nix.settings = {
          max-jobs = 1;
          cores = 6;
        };

        services.transmission = {
          openPeerPorts = true;
          openRPCPort = false;
        };

        rika = {
          sharedFolders = [ "/shared/Games" ];
          steamLibrary.users = [
            "rika"
            "satoko"
          ];
          bitlocker = lib.mkIf (config.age.secrets ? bitlocker-hinamizawa-shared) {
            keyFile = config.age.secrets.bitlocker-hinamizawa-shared.path;
            drives = {
              windows-shared = "/dev/disk/by-uuid/0cd42b48-325f-4851-8e4d-fc9ed4a4e08d";
              windows-shared-plus = "/dev/disk/by-uuid/3abcc218-fe8c-4539-afb5-cc94357813aa";
            };
          };
        };

        boot = {
          binfmt.emulatedSystems = [ "aarch64-linux" ];

          # Disk encryption
          initrd.luks.devices."luks-36bb58a5-3907-4ecc-99b8-3133907e4ab3".device =
            "/dev/disk/by-uuid/36bb58a5-3907-4ecc-99b8-3133907e4ab3";

          loader.limine.extraEntries = ''
            /Windows 11
              protocol: efi_boot_entry
              entry: Windows Boot Manager
          '';
        };

        fileSystems =
          let
            btrfsOpts = [
              "compress=zstd:1"
              "noatime"
            ];
          in
          {
            "/".options = btrfsOpts;
            "/home".options = btrfsOpts;
          };

        programs = {
          obs-studio = {
            enable = true;
            enableVirtualCamera = true;
          };
          steam.gamescopeSession.args = [
            "-w 1920"
            "-h 1080"
            "-r 240"
            "--rt"
            "--expose-wayland"
          ];
        };
      };
  };
}
