{
  flake.aspects.cli._.ghostty.homeManager = {
    key = "rika.cli.ghostty";
    imports = [
      (
        { lib, ... }:
        {
          programs.ghostty = {
            enable = true;
            settings = lib.mkAfter {
              scrollback-limit = 10000;
              clipboard-read = "allow";
              gtk-titlebar = false;
              clipboard-paste-protection = false;
            };
          };
        }
      )
    ];
  };
}
