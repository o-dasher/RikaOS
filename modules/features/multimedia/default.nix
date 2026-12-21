{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake.aspects.multimedia = {
    includes = [
      aspects.multimedia._.melba
      aspects.utilities._.study
    ];

    homeManager =
      { pkgs, ... }:
      {
        services.easyeffects.enable = true;

        programs = {
          # Video
          mpv.enable = true;
          obs-studio = {
            enable = true;
            plugins = with pkgs.obs-studio-plugins; [ obs-vaapi ];
          };
        };

        home.packages = with pkgs; [
          # Downloading
          transmission-remote-gtk

          # Video
          kdePackages.kdenlive

          # Drawing
          krita
        ];
      };
  };
}
