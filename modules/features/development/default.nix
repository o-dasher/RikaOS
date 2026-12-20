{ config, ... }:
let
  inherit (config.rika) modules;
in
{
  flake.modules.homeManager.development =
    { pkgs, ... }:
    {
      imports = [
        modules.homeManager.ai
        modules.homeManager.development-secrets
        modules.homeManager.direnv
        modules.homeManager.fish
        modules.homeManager.ghostty
        modules.homeManager.git
        modules.homeManager.gnome-keyring
        modules.homeManager.hyfetch
        modules.homeManager.neovim
        modules.homeManager.neovide
      ];

      home.packages = [ pkgs.wget ];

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
    };
}
