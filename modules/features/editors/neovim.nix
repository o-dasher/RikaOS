{ config, inputs, ... }:
let
  inherit (config) rika;
  inherit (rika) modules;
in
{
  flake-file.inputs.mnw.url = "github:Gerg-L/mnw";

  flake.modules.homeManager = {
    neovim =
      { pkgs, ... }:
      {
        programs.lazygit.enable = true;

        home.packages = [
          (import (rika.flakes + "/neovim/package.nix") {
            inherit (inputs) mnw;
            inherit pkgs;
          })
        ];
      };

    neovide =
      { pkgs, ... }:
      {
        imports = [ modules.homeManager.neovim ];

        programs.neovide.enable = true;
        home.packages = [ pkgs.source-code-pro ];
      };
  };
}
