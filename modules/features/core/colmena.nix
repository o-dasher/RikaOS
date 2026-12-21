{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (config) rika;
  targetSystems = lib.unique (map (c: c.system) (lib.attrValues rika.hosts));
in
{
  flake = {
    colmena = {
      meta = {
        nixpkgs = rika.pkgsFor.${lib.head targetSystems};
        nodeNixpkgs = lib.mapAttrs (_: cfg: rika.pkgsFor.${cfg.system}) rika.hosts;
        specialArgs = { inherit inputs; };
      };
    }
    // lib.mapAttrs (hostName: cfg: {
      imports = rika.mkSystemModules hostName cfg;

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
    }) rika.hosts;

    aspects.core._.colmena.nixos =
      { pkgs, ... }:
      {
        users = {
          groups.colmena = { };
          users.colmena = {
            isSystemUser = true;
            group = "colmena";
            shell = pkgs.bashInteractive;
            extraGroups = [ "wheel" ];
            openssh.authorizedKeys.keys = [ rika.sshKeys.rika ];
          };
        };

        security.sudo.extraRules = [
          {
            users = [ "colmena" ];
            commands = [
              {
                command = "ALL";
                options = [ "NOPASSWD" ];
              }
            ];
          }
        ];
      };
  };
}
