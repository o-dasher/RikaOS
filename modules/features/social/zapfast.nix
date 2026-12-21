{
  flake.aspects.social._.zapfast.homeManager = {
    key = "rika.social.zapfast";
    imports = [
      (
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          # ZapFast (via fastframe-fonts) resolves its Linux UI font by querying fontconfig for `system-ui`.
          zapfastFontconfig = pkgs.writeText "zapfast-fonts.conf" ''
            <?xml version="1.0"?>
            <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
            <fontconfig>
              <include ignore_missing="yes">/etc/fonts/fonts.conf</include>
              <dir>${pkgs.roboto}/share/fonts</dir>
              <match target="pattern">
                <test qual="any" name="family">
                  <string>system-ui</string>
                </test>
                <edit name="family" mode="prepend" binding="strong">
                  <string>Roboto</string>
                </edit>
              </match>
            </fontconfig>
          '';

          zapfast = config.rika.utils.wrapPackage {
            pkg = pkgs.zapfast;
            args = [
              "--set"
              "FONTCONFIG_FILE"
              "${zapfastFontconfig}"
              "--prefix"
              "PATH"
              ":"
              "${lib.makeBinPath [ pkgs.fontconfig.bin ]}"
            ];
          };
        in
        {
          home.packages = [
            zapfast
            pkgs.roboto
          ];

          xdg.autostart.entries = [
            (config.rika.utils.mkAutostartApp { pkg = zapfast; })
          ];

          rika.umbriel.windowRules = lib.mkOrder 303 [
            {
              match.app_id = "^(zapfast)$";
              default_workspace = "3";
              default_focused = false;
              default_maximize = true;
              default_scrolling_column_order = 3;
            }
          ];
        }
      )
    ];
  };
}
