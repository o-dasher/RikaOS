{
  pkgs,
  lib,
  config,
  ...
}:
let
  cfg = config.features.desktop.umbriel;
  toml = pkgs.formats.toml { };

  socialApps = [
    {
      enable = config.features.social.signal.enable;
      app_id = "^(signal)$";
    }
    {
      enable = config.programs.nixcord.discord.vencord.enable;
      app_id = "^(discord)$";
    }
    {
      enable = config.features.social.zapfast.enable;
      app_id = "^(zapfast)$";
    }
    {
      enable = config.features.social.fluxer.enable;
      app_id = "^(app\\.fluxer\\.FluxerDesktop)$";
    }
  ];

  windowRules =
    lib.optionals (config.profiles.browser.enable && config.profiles.browser.brave.enable) [
      {
        match.app_id = "^(brave-origin)$";
        default_workspace = "2";
        default_focused = false;
        default_maximize = true;
      }
    ]
    ++ lib.optionals config.programs.nixcord.discord.vencord.enable [
      {
        match = {
          app_id = "^(discord)$";
          title = "^(Discord Updater)$";
        };
        default_floating = true;
      }
    ]
    ++ lib.concatLists (
      lib.imap1 (
        order: app:
        lib.optionals app.enable [
          {
            match.app_id = app.app_id;
            default_workspace = "3";
            default_focused = false;
            default_maximize = true;
            default_scrolling_column_order = order;
          }
        ]
      ) socialApps
    );
in
{
  options.features.desktop.umbriel.enable = lib.mkEnableOption "Umbriel compositor.";

  config = lib.mkIf cfg.enable {
    features.desktop.wayland.enable = true;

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
        "umbriel/config.toml".source = ../../../../../dotfiles/umbriel/config.toml;

        "umbriel/theme.toml" = lib.mkIf config.features.desktop.theme.enable {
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
          // lib.optionalAttrs config.features.desktop.laptop.enable {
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
}
