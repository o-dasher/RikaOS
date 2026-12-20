{ config, ... }:
let
  inherit (config.rika) modules;
in
{
  flake.modules.nixos.transmission =
    { pkgs, ... }:
    {
      imports = [ modules.nixos.shared-folders ];

      services.transmission = {
        enable = true;
        package = pkgs.transmission_4;
        settings = {
          incomplete-dir-enabled = true;
          download-dir = "/shared/Media/Torrent";
          incomplete-dir = "/shared/Media/Torrent/.incomplete";
        };
      };

      rika.sharedFolders = [
        "/shared/Media"
        "/shared/Media/Torrent"
        "/shared/Media/Torrent/.incomplete"
      ];
    };
}
