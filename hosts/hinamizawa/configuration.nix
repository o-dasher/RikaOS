{
  config,
  lib,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
  ];

  stylix.image = ../../assets/Wallpapers/lain.jpg;
  profiles.desktop.enable = true;

  nix.settings = {
    max-jobs = 1;
    cores = 6;
  };

  services = {
    cloudflare-warp.enable = true;
    transmission = {
      openPeerPorts = true;
      openRPCPort = false;
    };
  };

  features = {
    gaming.enable = true;
    virtualization.enable = true;
    hardware.amdgpu.enable = true;
    nix.buildLimits.enable = true;
    networking = {
      enable = true;
      privacyIPv6.enable = true;
      vpn.enable = true;
      cloudflare.dns.enable = true;
    };
    boot = {
      eac.enable = true;
      hibernation.enable = true;
      limine.secure = {
        enable = true;
        encryptionUnlock.enable = true;
      };
    };
    services = {
      openssh.enable = true;
      openrgb.enable = true;
      noctalia-greeter.enable = true;
      transmission.enable = true;
    };
    filesystem = {
      steamLibrary = {
        enable = true;
        users = [
          "rika"
          "satoko"
        ];
      };
      sharedFolders = {
        enable = true;
        folderNames = [ "/shared/Games" ];
      };
      bitlocker = lib.mkIf (config.age.secrets ? bitlocker-hinamizawa-shared) {
        enable = true;
        keyFile = config.age.secrets.bitlocker-hinamizawa-shared.path;
        drives = {
          windows-shared = "/dev/disk/by-uuid/0cd42b48-325f-4851-8e4d-fc9ed4a4e08d";
          windows-shared-plus = "/dev/disk/by-uuid/3abcc218-fe8c-4539-afb5-cc94357813aa";
        };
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

  users = {
    groups.users.members = [ "transmission" ];
    users =
      let
        commonGroups = [
          "networkmanager"
          "video"
          "dialout"
          "input"
          "render"
          "libvirtd"
          "gamemode"
          "pipewire"
        ];
      in
      {
        rika = {
          isNormalUser = true;
          extraGroups = [
            "wheel"
            "adbusers"
            "transmission"
            "podman"
          ]
          ++ commonGroups;
        };
        satoko = {
          isNormalUser = true;
          extraGroups = commonGroups;
        };
      };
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
}
