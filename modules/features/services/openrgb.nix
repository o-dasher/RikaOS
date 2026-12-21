{ config, ... }:
let
  inherit (config) rika;
in
{
  flake.aspects.services._.openrgb = {
    nixos =
      { config, pkgs, ... }:
      let
        profileName = config.services.hardware.openrgb.startupProfile;
      in
      {
        services.hardware.openrgb = {
          enable = true;
          startupProfile = "black";
          package = pkgs.openrgb.withPlugins [ pkgs.openrgb-plugin-effects ];
        };

        systemd.tmpfiles.rules = [
          "d /var/lib/OpenRGB/profiles 0755 root root -"
          "L+ /var/lib/OpenRGB/Configuration.json - - - - ${rika.assets + "/OpenRGB/Configuration.json"}"
          "L+ /var/lib/OpenRGB/profiles/${profileName}.json - - - - ${rika.assets + "/OpenRGB/black.json"}"
        ];
      };

    homeManager =
      {
        config,
        lib,
        pkgs,
        osConfig ? null,
        ...
      }:
      let
        openrgb-autostart = pkgs.writeShellApplication {
          name = "openrgb-autostart";
          runtimeInputs = [ pkgs.util-linux ];
          text = ''
            exec flock -n -F -E 0 "''${XDG_RUNTIME_DIR:-/tmp}/openrgb-autostart.lock" \
              ${lib.getExe osConfig.services.hardware.openrgb.package} --startminimized
          '';
        };
      in
      {
        xdg.autostart.entries =
          lib.optionals (osConfig != null && osConfig.services.hardware.openrgb.enable)
            [
              (config.rika.utils.mkAutostartApp {
                pkg = openrgb-autostart;
              })
            ];
      };
  };
}
