{
  lib,
  config,
  ...
}:
{
  config = lib.mkIf config.features.desktop.theme.enable {
    stylix.targets =
      lib.genAttrs
        [
          "chromium"
          "console"
          "fish"
          "font-packages"
          "fontconfig"
          "gnome"
          "gtk"
          "limine"
          "qt"
        ]
        (_: {
          enable = true;
        });
  };
}
