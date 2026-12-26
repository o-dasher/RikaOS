{ config, inputs, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake-file.inputs.artcraft = {
    url = "github:ipeglin/artcraft-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.aspects.productivity._.artcraft = {
    includes = [ aspects.productivity ];

    homeManager = {
      key = "rika.productivity.artcraft";
      imports = [
        (
          { pkgs, ... }:
          {
            home.packages = [
              inputs.artcraft.packages.${pkgs.stdenv.hostPlatform.system}.photocraft
            ];
          }
        )
      ];
    };
  };
}
