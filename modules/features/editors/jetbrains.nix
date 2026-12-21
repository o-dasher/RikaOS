{ config, ... }:
let
  inherit (config) rika;
  inherit (config.flake) aspects;
in
{
  flake.aspects.editors._.jetbrains = {
    homeManager = {
      key = "rika.editors.jetbrains";
      xdg.configFile."ideavim/ideavimrc".source = rika.dotfiles + "/ideavim/ideavimrc";
    };

    _ = {
      datagrip = {
        includes = [ aspects.editors._.jetbrains ];
        homeManager =
          { pkgs, ... }:
          {
            home.packages = [ pkgs.datagrip ];
          };
      };

      rider = {
        includes = [ aspects.editors._.jetbrains ];
        homeManager =
          { pkgs, ... }:
          {
            home.packages = [ pkgs.rider ];
          };
      };

      clion = {
        includes = [ aspects.editors._.jetbrains ];
        homeManager =
          { pkgs, ... }:
          {
            home.packages = [ pkgs.clion ];
          };
      };

      android-studio = {
        includes = [ aspects.editors._.jetbrains ];
        homeManager =
          { pkgs, ... }:
          {
            home.packages = with pkgs; [
              android-tools
              android-studio
            ];
          };
      };
    };
  };
}
