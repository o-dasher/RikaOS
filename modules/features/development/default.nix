{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake.aspects.development = {
    includes = with aspects; [
      ai
      cli._.fish
      cli._.ghostty
      cli._.hyfetch
      core._.secrets._.development
      development._.direnv
      development._.git
      editors._.neovim._.neovide
      services._.gnome-keyring
    ];

    homeManager =
      { pkgs, ... }:
      {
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
  };
}
