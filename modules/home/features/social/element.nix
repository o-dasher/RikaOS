{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.features.social.element;
in
{
  options.features.social.element.enable = lib.mkEnableOption "Element.";

  config = lib.mkIf cfg.enable {
    home.packages = [
      (pkgs.symlinkJoin {
        name = "element-desktop";
        paths = [ pkgs.element-desktop ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/element-desktop \
            --add-flags "--password-store=gnome-libsecret"
        '';
      })
    ];
  };
}
