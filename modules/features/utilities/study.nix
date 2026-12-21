{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake.aspects.utilities._.study = {
    includes = [ aspects.utilities ];

    homeManager = {
      key = "rika.utilities.study";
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
  };
}
