{
  flake.aspects = {
    core.nixos =
      { lib, ... }:
      {
        options.rika.sharedFolders = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          description = "Shared folders with group write access (2770, users group).";
        };
      };

    filesystem._.shared-folders.nixos = {
      key = "rika.filesystem.shared-folders";
      imports = [
        (
          { config, lib, ... }:
          {
            rika.sharedFolders = [
              "/shared"
              "/shared/.config"
              "/shared/.config/public"
              "/shared/.config/private"
            ];

            programs.git.config.safe.directory = config.rika.sharedFolders;

            systemd.tmpfiles.settings.shared-folders = lib.genAttrs config.rika.sharedFolders (_: {
              d = {
                mode = "2770";
                user = "root";
                group = "users";
              };
              "a+".argument = "g:users:rwx,d:g:users:rwx";
            });
          }
        )
      ];
    };
  };
}
