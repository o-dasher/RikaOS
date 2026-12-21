{ config, ... }:
let
  inherit (config) rika;
  inherit (config.flake) aspects;
in
{
  flake.aspects = {
    core.homeManager =
      { lib, pkgs, ... }:
      let
        toml = pkgs.formats.toml { };
      in
      {
        options.rika.umbriel.windowRules = lib.mkOption {
          type = lib.types.listOf (lib.types.attrsOf toml.type);
          default = [ ];
          description = "Declarative Umbriel window rules contributed by application modules.";
        };
      };

    desktop._.umbriel = {
      includes = [
        aspects.desktop
        aspects.desktop._.wayland
      ];

      homeManager =
        {
          config,
          lib,
          pkgs,
          osConfig ? null,
          ...
        }:
        let
          toml = pkgs.formats.toml { };
          isLaptop = osConfig != null && osConfig.rika.hardware.laptop;
          inherit (config.rika.umbriel) windowRules;
        in
        {
          home = {
            pointerCursor.enable = true;
            packages = with pkgs; [
              app2unit
              xdg-terminal-exec
            ];
          };

          xdg = {
            portal = {
              enable = true;
              extraPortals = with pkgs; [
                xdg-desktop-portal-umbriel
                xdg-desktop-portal-gtk
              ];
              config.umbriel.default = [
                "umbriel"
                "gtk"
              ];
            };

            configFile = {
              "umbriel/config.toml".source = rika.dotfiles + "/umbriel/config.toml";

              "umbriel/theme.toml" = lib.mkIf config.stylix.enable {
                source = toml.generate "umbriel-theme.toml" {
                  colors = with config.lib.stylix.colors.withHashtag; {
                    background = base00;
                    accent_primary = base0D;
                    accent_secondary = base0E;
                    error = base08;
                    warning = base0A;
                    border = {
                      focused = base0D;
                      unfocused = base03;
                    };
                  };
                  input.cursor = {
                    theme = config.stylix.cursor.name;
                    inherit (config.stylix.cursor) size;
                  };
                };
              };

              "umbriel/rules.toml".source = toml.generate "umbriel-rules.toml" (
                lib.optionalAttrs (windowRules != [ ]) {
                  window_rule = windowRules;
                }
                // lib.optionalAttrs isLaptop {
                  output.eDP-1 = {
                    position = [
                      0
                      0
                    ];
                    workspaces = map toString (lib.range 1 10);
                  };
                  input.touchpad = {
                    natural_scroll = true;
                    tap = true;
                  };
                  events = {
                    lid_close = "umbriel msg output-disable eDP-1";
                    lid_open = "umbriel msg output-enable eDP-1";
                  };
                }
              );
            };
          };
        };
    };
  };
}
