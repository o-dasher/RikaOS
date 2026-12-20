{
  pkgs,
  lib,
  config,
  osConfig ? null,
  ...
}:
let
  cfg = config.profiles.development;
in
{
  options.profiles.development.enable = lib.mkEnableOption "Development profile.";

  config = lib.mkIf cfg.enable {
    services.gnome-keyring.enable = osConfig == null || !osConfig.services.gnome.gnome-keyring.enable;
    home.packages = with pkgs; [ wget ];

    programs = {
      jq.enable = true;
      grep.enable = true;
      ripgrep.enable = true;
      starship = {
        enable = true;
        settings.gcloud.disabled = true;
      };
      tmux = {
        enable = true;
        mouse = true;
        extraConfig = ''
          bind-key v split-window -h
        '';
      };
    };

    features = {
      ai.enable = lib.mkDefault true;
      terminal.ghostty.enable = lib.mkDefault true;

      cli = {
        fish.enable = lib.mkDefault true;
        hyfetch.enable = lib.mkDefault true;
      };

      development = {
        direnv.enable = lib.mkDefault true;
        git.enable = lib.mkDefault true;
        secrets.enable = lib.mkDefault true;
      };

      editors.neovim = {
        enable = lib.mkDefault true;
        neovide.enable = lib.mkDefault true;
      };
    };
  };
}
