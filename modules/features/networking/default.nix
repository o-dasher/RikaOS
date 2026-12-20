{ config, ... }:
let
  inherit (config.rika) modules;
in
{
  flake.modules.nixos = {
    networking.networking.networkmanager.enable = true;

    networking-privacy-ipv6 = {
      imports = [ modules.nixos.networking ];

      networking.networkmanager.settings.connection = {
        "ipv6.ip6-privacy" = 2;
        "ipv6.addr-gen-mode" = 1;
      };
    };

    networking-vpn =
      { pkgs, ... }:
      {
        imports = [ modules.nixos.networking ];

        networking.networkmanager.plugins = with pkgs; [
          networkmanager-openvpn
          networkmanager-openconnect
        ];
      };
  };
}
