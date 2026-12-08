{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.features.desktop.theme;
in
{
  options.features.desktop.theme.enable = lib.mkEnableOption "Desktop theming via Stylix." // {
    default = true;
  };

  config = lib.mkIf cfg.enable {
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
}
