{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (config) rika;
  inherit (config.flake) aspects;

  specialArgs = { inherit inputs; };

  mkHomeModules =
    {
      username,
      stateVersion,
      ...
    }:
    [
      (aspects.core.resolve { class = "homeManager"; })
      (aspects.users._.${username}.resolve { class = "homeManager"; })
      {
        home = {
          homeDirectory = "/home/${username}";
          inherit username stateVersion;
        };
      }
    ];

  mkSystemModules =
    hostName:
    {
      system,
      stateVersion,
      users ? [ ],
      ...
    }:
    [
      (aspects.core.resolve { class = "nixos"; })
      (aspects.hosts._.${hostName}.resolve { class = "nixos"; })
      inputs.home-manager.nixosModules.home-manager
      {
        nixpkgs = {
          pkgs = rika.pkgsFor.${system};
          hostPlatform = lib.mkDefault system;
        };
        networking.hostName = hostName;
        system.stateVersion = stateVersion;
        home-manager = {
          extraSpecialArgs = specialArgs;
          useGlobalPkgs = true;
          useUserPackages = true;
          users = lib.genAttrs users (
            username:
            { ... }:
            {
              imports = mkHomeModules {
                inherit stateVersion username;
              };
            }
          );
        };
      }
    ]
    ++ map (username: aspects.users._.${username}.nixos) users;
in
{
  options.rika = {
    hosts = lib.mkOption {
      default = { };
      description = "Host inventory used to generate NixOS, Home Manager, and Colmena outputs.";
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            system = lib.mkOption {
              type = lib.types.str;
              default = "x86_64-linux";
              description = "Target Nix system architecture.";
            };
            stateVersion = lib.mkOption {
              type = lib.types.str;
              description = "NixOS and Home Manager stateVersion for this host.";
            };
            users = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [ ];
              description = "Users managed on this host.";
            };
          };
        }
      );
    };

    mkSystemModules = lib.mkOption {
      type = lib.types.functionTo (lib.types.functionTo (lib.types.listOf lib.types.deferredModule));
      default = mkSystemModules;
      readOnly = true;
      internal = true;
      description = "Assemble NixOS module list for a host entry.";
    };
  };

  config = {
    flake-file.inputs.home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    flake = {
      nixosConfigurations = lib.mapAttrs (
        hostName: cfg:
        inputs.nixpkgs.lib.nixosSystem {
          inherit specialArgs;
          modules = mkSystemModules hostName cfg;
        }
      ) rika.hosts;

      homeConfigurations = lib.concatMapAttrs (
        hostName:
        cfg@{ system, users, ... }:
        lib.mergeAttrsList (
          map (
            username:
            let
              hmConfig = inputs.home-manager.lib.homeManagerConfiguration {
                extraSpecialArgs = specialArgs;
                pkgs = rika.pkgsFor.${system};
                modules = [
                  inputs.stylix.homeModules.stylix
                ]
                ++ mkHomeModules (cfg // { inherit username; });
              };
            in
            {
              "${username}" = hmConfig;
              "${username}@${hostName}" = hmConfig;
            }
          ) users
        )
      ) rika.hosts;
    };
  };
}
