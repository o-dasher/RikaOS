{
  flake.aspects.social._.fluxer.homeManager = {
    key = "rika.social.fluxer";
    imports = [
      (
        {
          config,
          lib,
          pkgs,
          ...
        }:
        {
          home.packages = [ pkgs.fluxer-bin ];

          xdg.autostart.entries = [
            (config.rika.utils.mkAutostartApp { pkg = pkgs.fluxer-bin; })
          ];

          rika.umbriel.windowRules = lib.mkOrder 304 [
            {
              match.app_id = "^(app\\.fluxer\\.FluxerDesktop)$";
              default_workspace = "3";
              default_focused = false;
              default_maximize = true;
              default_scrolling_column_order = 4;
            }
          ];
        }
      )
    ];
  };
}
