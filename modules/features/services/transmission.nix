{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake.aspects.services._.transmission = {
    includes = [ aspects.filesystem._.shared-folders ];

    nixos =
      { pkgs, ... }:
      {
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
  };
}
