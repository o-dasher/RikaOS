{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.profiles.social;
  thunderbirdProfile = "thiago-gmail";

  elementDesktop = pkgs.symlinkJoin {
    name = "element-desktop";
    paths = [ pkgs.element-desktop ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/element-desktop \
        --add-flags "--password-store=gnome-libsecret"
    '';
  };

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

  zapfast = pkgs.symlinkJoin {
    name = "zapfast-${pkgs.zapfast.version}";
    paths = [ pkgs.zapfast ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    meta.mainProgram = "zapfast";
    postBuild = ''
      rm "$out/bin/zapfast"
      makeWrapper "${lib.getExe pkgs.zapfast}" "$out/bin/zapfast" \
        --set FONTCONFIG_FILE "${zapfastFontconfig}" \
        --prefix PATH : "${lib.makeBinPath [ pkgs.fontconfig.bin ]}"
    '';
  };
in
{
  options.profiles.social.enable = lib.mkEnableOption "Social profile.";

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        home.packages = [
          elementDesktop
          pkgs.fluxer-bin
          pkgs.roboto
          pkgs.signal-desktop
          zapfast
        ];

        xdg.autostart.entries = map (pkg: config.rika.utils.mkAutostartApp { inherit pkg; }) [
          config.programs.nixcord.finalPackage.discord
          pkgs.fluxer-bin
          pkgs.signal-desktop
          zapfast
        ];

        programs.nixcord = {
          enable = true;
          discord = {
            openASAR.enable = false;
            krisp.enable = true;
            vencord.enable = true;
          };
          config.plugins = {
            fakeNitro.enable = true;
            webScreenShareFixes.enable = true;
          };
        };
      }
      (lib.mkIf config.rika.utils.hasSecrets {
        programs.thunderbird = {
          enable = true;
          profiles.${thunderbirdProfile}.isDefault = true;
        };

        accounts.email = {
          maildirBasePath = "Mail";
          accounts.thiago-gmail = {
            primary = true;
            flavor = "gmail.com";
            imap = {
              host = "imap.gmail.com";
              authentication = lib.mkDefault "plain";
            };
            smtp = {
              host = "smtp.gmail.com";
              authentication = lib.mkDefault "plain";
            };
            thunderbird = {
              enable = true;
              profiles = [ thunderbirdProfile ];
            };
          };
        };
      })
    ]
  );
}
