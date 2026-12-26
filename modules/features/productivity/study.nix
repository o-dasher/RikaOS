{
  flake.aspects.productivity._.study.homeManager = {
    key = "rika.productivity.study";
    imports = [
      (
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
        }
      )
    ];
  };
}
