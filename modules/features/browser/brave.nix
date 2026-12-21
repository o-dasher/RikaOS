{
  flake.aspects.browser._.brave.homeManager = {
    key = "rika.browser.brave";
    imports = [
      (
        {
          config,
          lib,
          pkgs,
          ...
        }:
        {
          programs.brave = {
            enable = true;
            package = pkgs.brave-origin;
            commandLineArgs = [ "--remote-debugging-port=9222" ];
            extensions = [
              "nngceckbapebfimnlniiiahkandclblb" # Bitwarden
              "eimadpbcbfnmbkopoojfekhnkhdbieeh" # Dark Reader
              "ehdehfcjlmekjdolbbmjgokdfeoocccd" # osu! subdivide nations
            ];
          };

          xdg.autostart.entries = [
            (config.rika.utils.mkAutostartApp { pkg = config.programs.brave.finalPackage; })
          ];

          rika.umbriel.windowRules = lib.mkOrder 100 [
            {
              match.app_id = "^(brave-origin)$";
              default_workspace = "2";
              default_focused = false;
              default_maximize = true;
            }
          ];
        }
      )
    ];
  };
}
