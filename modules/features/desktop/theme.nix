{ config, inputs, ... }:
let
  inherit (config.rika) modules;
in
{
  flake-file.inputs.stylix = {
    url = "github:nix-community/stylix";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      systems.follows = "systems";
      flake-parts.follows = "flake-parts";
    };
  };

  flake.modules = {
    generic.theme =
      { pkgs, ... }:
      {
        stylix = {
          enable = true;
          autoEnable = false;
          # TODO: Stylix master lags nixpkgs' 27.05 release bump - revisit and remove on next flake-update.
          enableReleaseChecks = false;
          polarity = "dark";
          base16Scheme = "${pkgs.base16-schemes}/share/themes/rose-pine.yaml";

          cursor = {
            name = "BreezeX-RosePine-Linux";
            package = pkgs.rose-pine-cursor;
            size = 16;
          };

          icons = {
            package = pkgs.whitesur-icon-theme;
            dark = "WhiteSur-dark";
            light = "WhiteSur-light";
          };

          opacity = {
            popups = 0.90;
            terminal = 0.9;
            desktop = 0.6;
          };

          fonts = {
            monospace = {
              package = pkgs.nerd-fonts.jetbrains-mono;
              name = "JetBrainsMono Nerd Font";
            };
            sansSerif = {
              package = pkgs.noto-fonts;
              name = "Noto Sans";
            };
            serif = {
              package = pkgs.noto-fonts;
              name = "Noto Serif";
            };
            sizes = {
              desktop = 9;
              applications = 12;
              popups = 12;
            };
          };
        };
      };

    nixos.theme =
      { lib, ... }:
      {
        imports = [
          inputs.stylix.nixosModules.stylix
          modules.generic.theme
        ];

        stylix.targets =
          lib.genAttrs
            [
              "chromium"
              "console"
              "fish"
              "font-packages"
              "fontconfig"
              "gnome"
              "gtk"
              "limine"
              "qt"
            ]
            (_: {
              enable = true;
            });
      };

    homeManager.theme =
      { config, lib, ... }:
      {
        imports = [ modules.generic.theme ];

        gtk.colorScheme = config.stylix.polarity;

        stylix = {
          icons.enable = true;
          targets =
            lib.genAttrs
              [
                "fcitx5"
                "fish"
                "font-packages"
                "fontconfig"
                "ghostty"
                "gtk"
                "lazygit"
                "mangohud"
                "mpv"
                "noctalia"
                "qt"
                "starship"
                "tmux"
                "yazi"
                "zathura"
                "zed"
              ]
              (_: {
                enable = true;
              })
            // {
              kde = {
                enable = true;
                useWallpaper = false;
              };
              librewolf = {
                enable = true;
                profileNames = [ "default" ];
              };
            };
        };
      };
  };
}
