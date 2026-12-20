{
  pkgs,
  lib,
  config,
  ...
}:
let
  cfg = config.profiles.multimedia;
in
{
  options.profiles.multimedia.enable = lib.mkEnableOption "Multimedia profile.";

  config = lib.mkIf cfg.enable {
    services.easyeffects.enable = true;
    profiles.study.enable = lib.mkDefault true;
    features.multimedia.melba.enable = lib.mkDefault true;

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
