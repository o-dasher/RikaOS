{ config, ... }:
{
  gtk.colorScheme = config.stylix.polarity;

  stylix = {
    icons.enable = true;
    targets = {
      nixcord.enable = false;
      kde.useWallpaper = false;
      librewolf.profileNames = [ "default" ];
    };
  };
}
