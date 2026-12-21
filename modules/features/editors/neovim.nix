{ config, inputs, ... }:
let
  inherit (config) rika;
  inherit (config.flake) aspects;
in
{
  flake-file.inputs.mnw.url = "github:Gerg-L/mnw";

  flake.aspects.editors._.neovim = {
    homeManager = {
      key = "rika.editors.neovim";
      imports = [
        (
          { pkgs, ... }:
          {
            programs.lazygit.enable = true;

            home.packages = [
              (import (rika.flakes + "/neovim/package.nix") {
                inherit (inputs) mnw;
                inherit pkgs;
              })
            ];
          }
        )
      ];
    };

    _.neovide = {
      includes = [ aspects.editors._.neovim ];

      homeManager =
        { pkgs, ... }:
        {
          programs.neovide.enable = true;
          home.packages = [ pkgs.source-code-pro ];
        };
    };
  };
}
