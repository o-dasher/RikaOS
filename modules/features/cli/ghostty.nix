{
  flake.modules.homeManager.ghostty =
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
    };
}
