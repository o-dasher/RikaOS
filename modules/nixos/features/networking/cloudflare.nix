{
  lib,
  config,
  ...
}:
let
  cfg = config.features.networking;
in
{
  options.features.networking.cloudflare = {
    dns.enable = lib.mkEnableOption "Cloudflare DNS resolution.";
    warp.enable = lib.mkEnableOption "Cloudflare WARP client.";
  };

  config = lib.mkIf cfg.enable {
    services = lib.mkMerge [
      (lib.mkIf cfg.cloudflare.warp.enable {
        cloudflare-warp.enable = true;
      })
      (lib.mkIf cfg.cloudflare.dns.enable {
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
      })
    ];
  };
}
