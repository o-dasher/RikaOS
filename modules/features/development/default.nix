{
  flake.aspects.development.homeManager = {
    key = "rika.development";
    imports = [
      (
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
        }
      )
    ];
  };
}
