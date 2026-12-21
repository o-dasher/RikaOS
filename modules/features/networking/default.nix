{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake.aspects.networking = {
    nixos = {
      key = "rika.networking";
      networking.networkmanager.enable = true;
    };

    _ = {
      privacy-ipv6 = {
        includes = [ aspects.networking ];

        nixos.networking.networkmanager.settings.connection = {
          "ipv6.ip6-privacy" = 2;
          "ipv6.addr-gen-mode" = 1;
        };
      };

      vpn = {
        includes = [ aspects.networking ];

        nixos =
          { pkgs, ... }:
          {
            networking.networkmanager.plugins = with pkgs; [
              networkmanager-openvpn
              networkmanager-openconnect
            ];
          };
      };
    };
  };
}
