{ inputs, ... }:
{
  imports = [
    inputs.flake-file.flakeModules.dendritic
    inputs.flake-aspects.flakeModule
    inputs.home-manager.flakeModules.home-manager
  ];

  systems = import inputs.systems;

  flake-file = {
    description = "RikaOS";
    inputs = {
      flake-aspects.url = "github:denful/flake-aspects";
      nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
      systems.url = "github:nix-systems/default";
    };
  };
}
