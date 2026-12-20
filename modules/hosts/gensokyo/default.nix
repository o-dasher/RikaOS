{ config, ... }:
let
  inherit (config) rika;
  inherit (rika) modules;
in
{
  rika.hosts.gensokyo = {
    stateVersion = "24.05";
    system = "x86_64-linux";
    users = [ "thiago" ];
  };

  flake.modules.nixos.host-gensokyo = {
    imports = [
      ./_hardware.nix
      modules.nixos.cloudflare-dns
      modules.nixos.desktop
      modules.nixos.laptop
      modules.nixos.networking
      modules.nixos.networking-privacy-ipv6
      modules.nixos.noctalia
      modules.nixos.openssh
      modules.nixos.virtualization
    ];

    stylix.image = rika.assets + "/Wallpapers/cirnosunset.jpg";

    services = {
      tailscale.enable = true;
      tlp.enable = true;
    };

    fileSystems."/mnt/data" = {
      device = "/dev/disk/by-uuid/749d870c-a88c-4c37-82ea-a9807c24cfea";
      fsType = "ext4";
      options = [
        "noatime"
        "nofail"
        "x-systemd.automount"
        "x-systemd.idle-timeout=60"
      ];
    };
  };
}
