{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake.aspects.networking._.cloudflare._ = {
    warp.nixos.services.cloudflare-warp.enable = true;

    dns = {
      includes = [ aspects.networking ];

      nixos = {
        networking.networkmanager = {
          dns = "systemd-resolved";
          settings.connection = {
            "ipv4.ignore-auto-dns" = true;
            "ipv6.ignore-auto-dns" = true;
          };
        };

        services = {
          resolved = {
            enable = true;
            settings.Resolve = {
              DNS = [ "127.0.0.1:5053" ];
              Domains = [ "~." ];
              FallbackDNS = [
                "1.1.1.1#one.one.one.one"
                "1.0.0.1#one.one.one.one"
                "2606:4700:4700::1111#one.one.one.one"
                "2606:4700:4700::1001#one.one.one.one"
              ];
            };
          };

          dnsproxy = {
            enable = true;
            flags = [
              "-l"
              "127.0.0.1"
              "-p"
              "5053"
              "-u"
              "https://cloudflare-dns.com/dns-query"
              "-b"
              "1.1.1.1"
              "-b"
              "1.0.0.1"
              "-b"
              "2606:4700:4700::1111"
              "-b"
              "2606:4700:4700::1001"
              "--upstream-mode=parallel"
            ];
          };
        };
      };
    };
  };
}
