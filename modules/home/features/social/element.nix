{
  lib,
  config,
  pkgs,
  ...
}:
let
  modCfg = config.features.social;
  cfg = modCfg.element;
in
{
  options.features.social.element.enable = lib.mkEnableOption "Element.";

  config = lib.mkIf (modCfg.enable && cfg.enable) {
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
