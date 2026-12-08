{
  description = "RikaOS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    systems.url = "github:nix-systems/default";
    mnw.url = "github:Gerg-L/mnw";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        flake-parts.follows = "flake-parts";
      };
    };
    nix-gaming = {
      url = "github:fufexan/nix-gaming";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-compat.follows = "git-hooks/flake-compat";
        flake-parts.follows = "flake-parts";
        git-hooks.follows = "git-hooks";
      };
    };
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    nixcord = {
      url = "github:FlameFlag/nixcord";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    melba = {
      url = "github:nekomario28/melba?dir=crates/melba";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-cachyos-kernel = {
      url = "github:xddxdd/nix-cachyos-kernel/release";
      inputs = {
        flake-parts.follows = "flake-parts";
        flake-compat.follows = "git-hooks/flake-compat";
      };
    };
  };

  outputs =
    inputs@{
      nixpkgs,
      home-manager,
      agenix,
      flake-parts,
      nix-cachyos-kernel,
      nixcord,
      stylix,
      ...
    }:
    let
      inherit (nixpkgs) lib;

      # Single source of truth for the Lix revision package set used across the flake
      lixSet = pkgs: pkgs.lixPackageSets.stable;

      systemConfigs = {
        hinamizawa = {
          stateVersion = "26.05";
          system = "x86_64-linux";
          users = [
            "rika"
            "satoko"
          ];
        };
        gensokyo = {
          stateVersion = "24.05";
          system = "x86_64-linux";
          users = [ "thiago" ];
        };
      };

      targetSystems = lib.unique (map (c: c.system) (lib.attrValues systemConfigs));

      extraSpecialArgs = {
        inherit inputs;
        nixCaches = {
          extra-substituters = [
            "https://cache.nixos.org"
            "https://nix-community.cachix.org"
            "https://hercules-ci.cachix.org"
            "https://cache.numtide.com"
            "https://cache.lantian.pub/lantian"
          ];
          extra-trusted-public-keys = [
            "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
            "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
            "hercules-ci.cachix.org-1:ZZeDl9Va+xe9j+KqdzoBZMFJHVQ42Uu/c/1/KMC5Lw0="
            "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
            "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
          ];
        };
      };

      pkgsFor = lib.genAttrs targetSystems (
        system:
        import nixpkgs {
          inherit system;
          overlays = [
            nix-cachyos-kernel.overlays.pinned
            (_final: prev: {
              # Lix
              inherit (lixSet prev)
                nixpkgs-review
                nix-eval-jobs
                nix-fast-build
                colmena
                ;
            })
          ];
          config = {
            allowUnfree = true;
            # TODO: https://github.com/NixOS/nixpkgs/issues/590447 - revisit and remove on next flake-update.
            permittedInsecurePackages = [
              "rider-2026.2.4"
              "clion-2026.2.4.1"
            ];
          };
        }
      );

      mkHomeModules =
        hostName:
        {
          username,
          stateVersion,
          ...
        }:
        [
          ./modules/home
          ./hosts/${hostName}/users/${username}
          agenix.homeManagerModules.default
          nixcord.homeModules.nixcord
          {
            home = {
              enableNixpkgsReleaseCheck = false;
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
          { nix.package = (lixSet pkgsFor.${system}).lix; }
          ./modules/nixos
          ./hosts/${hostName}/configuration.nix
          stylix.nixosModules.stylix
          agenix.nixosModules.default
          home-manager.nixosModules.home-manager
          {
            nixpkgs.pkgs = pkgsFor.${system};
            networking = { inherit hostName; };
            system = { inherit stateVersion; };
            home-manager = {
              inherit extraSpecialArgs;
              useGlobalPkgs = true;
              useUserPackages = true;
              users = lib.genAttrs users (
                username: { ... }: {
                  imports = mkHomeModules hostName {
                    inherit stateVersion username;
                  };
                }
              );
            };
          }
        ];
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = import inputs.systems;
      imports = [ inputs.git-hooks.flakeModule ];

      perSystem =
        {
          config,
          pkgs,
          ...
        }:
        {
          formatter = pkgs.nixfmt-tree;

          packages = rec {
            neovim = import ./packages/neovim.nix {
              inherit (inputs) mnw;
              inherit pkgs;
            };
            neovim-dev = neovim.devMode;
          };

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

      flake = {
        nixosConfigurations = lib.mapAttrs (
          hostName: cfg:
          lib.nixosSystem {
            specialArgs = extraSpecialArgs;
            inherit (cfg) system;
            modules = mkSystemModules hostName cfg;
          }
        ) systemConfigs;

        homeConfigurations = lib.concatMapAttrs (
          hostName:
          cfg@{ system, users, ... }:
          lib.mergeAttrsList (
            map (
              username:
              let
                hmConfig = home-manager.lib.homeManagerConfiguration {
                  inherit extraSpecialArgs;
                  pkgs = pkgsFor.${system};
                  modules = [
                    { nix.package = (lixSet pkgsFor.${system}).lix; }
                    stylix.homeModules.stylix
                  ]
                  ++ mkHomeModules hostName (cfg // { inherit username; });
                };
              in
              {
                "${username}" = hmConfig;
                "${username}@${hostName}" = hmConfig;
              }
            ) users
          )
        ) systemConfigs;

        colmena = {
          meta = {
            nixpkgs = pkgsFor.${lib.head targetSystems};
            nodeNixpkgs = lib.mapAttrs (_: cfg: pkgsFor.${cfg.system}) systemConfigs;
            specialArgs = extraSpecialArgs;
          };
        }
        // lib.mapAttrs (hostName: cfg: {
          imports = mkSystemModules hostName cfg;

          # Workaround: Colmena's eval.nix injects its evaluator package config (meta.nixpkgs.config)
          # into the node. However, NixOS asserts that nixpkgs.config must be empty when
          # nixpkgs.pkgs is explicitly defined by the user.
          nixpkgs.config = lib.mkForce { };
          deployment = {
            targetHost = hostName;
            targetUser = "colmena";
            tags = [ hostName ];
            buildOnTarget = false;
          };
        }) systemConfigs;
      };
    };
}
