{
  flake.aspects.social._.signal.homeManager = {
    key = "rika.social.signal";
    imports = [
      (
        {
          config,
          lib,
          pkgs,
          ...
        }:
        {
          home.packages = [ pkgs.signal-desktop ];

          xdg.autostart.entries = [
            (config.rika.utils.mkAutostartApp { pkg = pkgs.signal-desktop; })
          ];

          rika.umbriel.windowRules = lib.mkOrder 301 [
            {
              match.app_id = "^(signal)$";
              default_workspace = "3";
              default_focused = false;
              default_maximize = true;
              default_scrolling_column_order = 1;
            }
          ];
        }
      )
    ];
  };
}
