{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake.aspects.development._.git = {
    includes = [ aspects.development ];

    homeManager =
      {
        lib,
        osConfig ? null,
        ...
      }:
      let
        localHostName = if osConfig != null then osConfig.networking.hostName else null;
      in
      {
        programs = {
          gh.enable = true;
          ssh = {
            enable = true;
            enableDefaultConfig = false;
            settings = {
              "*".SetEnv.TERM = "xterm-256color";
              "github.com" = {
                HostName = "github.com";
                User = "git";
                IdentityFile = "~/.ssh/id_ed25519";
              };
              "github.com-thiago" = {
                HostName = "github.com";
                User = "git";
                IdentityFile = "~/.ssh/id_ed25519-thiago";
              };
            }
            // lib.optionalAttrs (localHostName != null) {
              "${localHostName}" = {
                HostName = "127.0.0.1";
                User = "root";
                IdentityFile = "~/.ssh/id_ed25519";
              };
            };
          };
          git = {
            enable = true;
            signing.format = null;
            settings.safe.directory = lib.mkIf (osConfig != null) osConfig.rika.sharedFolders;
          };
        };
      };
  };
}
