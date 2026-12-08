{
  lib,
  config,
  pkgs,
  osConfig ? null,
  ...
}:
let
  cfg = config.profiles.gaming;
  steamPackage = if osConfig != null then osConfig.programs.steam.package else pkgs.steam;
  # Wrap goverlay in FHS environment so it can find vkbasalt
  goverlay-fhs = pkgs.buildFHSEnv {
    name = "goverlay";
    runScript = "goverlay";
    targetPkgs =
      _: with pkgs; [
        goverlay
        vkbasalt
      ];
    extraInstallCommands = ''
      mkdir -p $out/share
      ln -s ${pkgs.goverlay}/share/applications $out/share/applications
      ln -s ${pkgs.goverlay}/share/icons $out/share/icons
    '';
  };
in
{
  options.profiles.gaming.enable = lib.mkEnableOption "Gaming profile.";

  config = lib.mkIf cfg.enable {
    features.gaming.mangohud.enable = true;

    home = {
      packages = with pkgs; [
        goverlay-fhs
        heroic
        parsec-bin
        vulkan-tools
      ];

      # Heroic owns config.json, so patch the key in place to silence "outdated" notifications.
      activation.heroicDisableUpdateCheck = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        cfgFile="${config.xdg.configHome}/heroic/config.json"
        if [ -f "$cfgFile" ]; then
          tmp=$(mktemp)
          ${lib.getExe pkgs.jq} '.defaultSettings.checkForUpdatesOnStartup = false' "$cfgFile" > "$tmp" \
            && run mv "$tmp" "$cfgFile"
        fi
      '';
    };

    xdg = {
      configFile."heroic/tools/proton/GE-Proton".source = pkgs.proton-ge-bin.steamcompattool;
      autostart.entries = [
        (config.rika.utils.mkAutostartApp { pkg = pkgs.heroic; })
        (config.rika.utils.mkAutostartApp {
          pkg = steamPackage;
          args = "-silent";
        })
      ];
    };
  };
}
