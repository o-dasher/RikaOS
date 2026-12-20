{
  config,
  inputs,
  lib,
  ...
}:
let
  # Single source of truth for the Lix revision package set used across the flake
  lixSet = pkgs: pkgs.lixPackageSets.stable;

  targetSystems = lib.unique (map (c: c.system) (lib.attrValues config.rika.hosts));

  pkgsFor = lib.genAttrs targetSystems (
    system:
    import inputs.nixpkgs {
      inherit system;
      overlays = [
        inputs.nix-cachyos-kernel.overlays.pinned
        (_final: prev: {
          # Lix
          inherit (lixSet prev)
            colmena
            lix
            nix-eval-jobs
            nix-fast-build
            nixpkgs-review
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
in
{
  options.rika.pkgsFor = lib.mkOption {
    type = lib.types.lazyAttrsOf lib.types.pkgs;
    default = pkgsFor;
    readOnly = true;
    internal = true;
    description = "Instantiated nixpkgs sets per target system with overlays and config.";
  };

  config = {
    flake-file.inputs.nix-cachyos-kernel = {
      url = "github:xddxdd/nix-cachyos-kernel/release";
      inputs = {
        flake-parts.follows = "flake-parts";
        flake-compat.follows = "git-hooks/flake-compat";
      };
    };

    perSystem =
      { system, ... }:
      {
        _module.args.pkgs = pkgsFor.${system} or (import inputs.nixpkgs { inherit system; });
      };
  };
}
