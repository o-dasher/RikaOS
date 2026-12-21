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
    nixos = {
      key = "rika.gaming.nixos";
      imports = [
        (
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
          }
        )
      ];
    };

    homeManager = {
      key = "rika.gaming.home";
      imports = [
        (
          { pkgs, ... }:
          {
            home.packages = with pkgs; [
              goverlay
              parsec-bin
              vulkan-tools
            ];
          }
        )
      ];
    };
  };
}
