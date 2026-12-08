{
  pkgs,
  lib,
  config,
  ...
}:
let
  cfg = config.profiles.development;
in
{
  options.profiles.development.enable = lib.mkEnableOption "Development profile.";

  config = lib.mkIf cfg.enable {
    services.gnome-keyring.enable = true;

    home = {
      packages = with pkgs; [ wget ];
      sessionVariablesExtra = lib.mkIf config.rika.utils.hasSecrets ''
        if [ -r "/run/agenix/gemini-api-key" ]; then
          export GEMINI_API_KEY=$(cat "/run/agenix/gemini-api-key")
        fi
      '';
    };

    programs = {
      fastfetch.enable = true;
      jq.enable = true;
      grep.enable = true;
      ripgrep.enable = true;
      hyfetch = {
        enable = true;
        settings = {
          preset = "bisexual";
          mode = "rgb";
          color_align.mode = "horizontal";
          backend = "fastfetch";
          pride_month_disable = false;
        };
      };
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
      ai.enable = true;
      cli.fish.enable = true;
      editors.neovim.enable = true;
      terminal.ghostty.enable = true;
      development = {
        direnv.enable = true;
        git.enable = true;
      };
    };
  };
}
