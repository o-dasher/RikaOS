{ config, ... }:
let
  inherit (config.rika) modules;
in
{
  flake.modules.homeManager.multimedia =
    { pkgs, ... }:
    {
      imports = [
        modules.homeManager.melba
        modules.homeManager.study
      ];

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
}
