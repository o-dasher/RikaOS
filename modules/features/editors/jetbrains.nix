{ config, ... }:
let
  inherit (config) rika;
  inherit (rika) modules;
in
{
  flake.modules.homeManager = {
    jetbrains.xdg.configFile."ideavim/ideavimrc".source = rika.dotfiles + "/ideavim/ideavimrc";

    datagrip =
      { pkgs, ... }:
      {
        imports = [ modules.homeManager.jetbrains ];
        home.packages = [ pkgs.datagrip ];
      };

    rider =
      { pkgs, ... }:
      {
        imports = [ modules.homeManager.jetbrains ];
        home.packages = [ pkgs.rider ];
      };

    clion =
      { pkgs, ... }:
      {
        imports = [ modules.homeManager.jetbrains ];
        home.packages = [ pkgs.clion ];
      };

    android-studio =
      { pkgs, ... }:
      {
        imports = [ modules.homeManager.jetbrains ];
        home.packages = with pkgs; [
          android-tools
          android-studio
        ];
      };
  };
}
