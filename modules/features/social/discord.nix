{ inputs, ... }:
{
  flake-file.inputs.nixcord = {
    url = "github:FlameFlag/nixcord";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      home-manager.follows = "home-manager";
    };
  };

  flake.aspects.social._.discord.homeManager = {
    key = "rika.social.discord";
    imports = [
      inputs.nixcord.homeModules.nixcord
      (
        { config, lib, ... }:
        {
          xdg.autostart.entries = [
            (config.rika.utils.mkAutostartApp { pkg = config.programs.nixcord.finalPackage.phoenix; })
          ];

          programs.nixcord = {
            enable = true;
            config.plugins.sunbird.fakenitro.enable = true;
            discord.phoenix = {
              enable = true;
              clientMod = "sunbird";
            };
          };

          rika.umbriel.windowRules = lib.mkOrder 302 [
            {
              match.app_id = "^(com\\.discord\\.libdiscord)$";
              default_workspace = "3";
              default_focused = false;
              default_maximize = true;
              default_scrolling_column_order = 2;
            }
          ];
        }
      )
    ];
  };
}
