{
  config,
  lib,
  ...
}:
{
  config = lib.mkIf config.features.desktop.theme.enable {
    gtk.colorScheme = config.stylix.polarity;

    stylix = {
      icons.enable = true;
      targets =
        lib.genAttrs
          [
            "fcitx5"
            "fish"
            "font-packages"
            "fontconfig"
            "ghostty"
            "gtk"
            "lazygit"
            "mangohud"
            "mpv"
            "noctalia"
            "qt"
            "starship"
            "tmux"
            "yazi"
            "zathura"
            "zed"
          ]
          (_: {
            enable = true;
          })
        // {
          kde = {
            enable = true;
            useWallpaper = false;
          };
          librewolf = {
            enable = true;
            profileNames = [ "default" ];
          };
        };
    };
  };
}
