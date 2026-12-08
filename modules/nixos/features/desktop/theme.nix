{ lib, ... }:
{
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
}
