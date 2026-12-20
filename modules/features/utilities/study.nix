{
  flake.modules.homeManager.study =
    { config, pkgs, ... }:
    {
      programs = {
        # Documents / PDF
        zathura.enable = true;

        # eBooks
        foliate = {
          enable = true;
          package = config.rika.utils.wrapPackage {
            pkg = pkgs.foliate;
            args = [
              "--set"
              "GDK_BACKEND"
              "x11"
            ];
          };
        };
      };
    };
}
