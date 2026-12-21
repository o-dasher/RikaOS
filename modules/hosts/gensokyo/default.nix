{ config, ... }:
let
  inherit (config) rika;
  inherit (config.flake) aspects;
in
{
  rika.hosts.gensokyo = {
    stateVersion = "24.05";
    system = "x86_64-linux";
    users = [ "thiago" ];
  };

  flake.aspects.hosts._.gensokyo = {
    includes = with aspects; [
      desktop
      desktop._.noctalia
      hardware._.laptop
      networking
      networking._.cloudflare._.dns
      networking._.openssh
      networking._.privacy-ipv6
      virtualization
    ];

    nixos = {
      imports = [ ./_hardware.nix ];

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
  };
}
