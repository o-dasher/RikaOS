{ inputs, ... }:
{
  imports = [ inputs.git-hooks.flakeModule ];

  flake-file.inputs.git-hooks = {
    url = "github:cachix/git-hooks.nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  perSystem =
    { config, pkgs, ... }:
    {
      formatter = pkgs.nixfmt-tree;

      pre-commit.settings.hooks = {
        # Formatters
        nixfmt.enable = true;
        stylua.enable = true;

        # Linters & Static Analysis
        biome.enable = true;
        deadnix.enable = true;
        statix.enable = true;

        # Hygiene
        trim-trailing-whitespace.enable = true;
        end-of-file-fixer.enable = true;
      };

      devShells.default = pkgs.mkShell {
        inherit (config.pre-commit) shellHook;
        packages =
          with pkgs;
          [
            # lsps
            marksman
            nixd
            lua-language-server
            vscode-json-languageserver
          ]
          ++ config.pre-commit.settings.enabledPackages;
      };
    };
}
