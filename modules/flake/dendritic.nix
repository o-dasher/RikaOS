{ inputs, ... }:
{
  imports = [
    inputs.flake-file.flakeModules.dendritic
    inputs.home-manager.flakeModules.home-manager
  ];

  systems = import inputs.systems;

  flake-file = {
    description = "RikaOS";
    inputs = {
      nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
      systems.url = "github:nix-systems/default";
    };
  };
}
