{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake-file.inputs.nix-gaming = {
    url = "github:fufexan/nix-gaming";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      flake-compat.follows = "git-hooks/flake-compat";
      flake-parts.follows = "flake-parts";
      git-hooks.follows = "git-hooks";
    };
  };

  flake.aspects.gaming = {
    includes = with aspects.gaming._; [
      gamemode
      gamescope
      heroic
      mangohud
      steam
    ];

    nixos =
      { pkgs, ... }:
      {
        boot = {
          kernelModules = [ "ntsync" ];
          zswap.enable = true;
        };

        hardware = {
          uinput.enable = true;
          opentabletdriver = {
            enable = true;
            daemon.enable = true;
          };
        };

        services.ananicy = {
          enable = true;
          package = pkgs.ananicy-cpp;
          rulesProvider = pkgs.ananicy-rules-cachyos;
        };
      };

    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          goverlay
          parsec-bin
          vulkan-tools
        ];
      };
  };
}
