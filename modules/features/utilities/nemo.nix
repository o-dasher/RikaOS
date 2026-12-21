{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake.aspects.utilities._.nemo = {
    includes = [ aspects.utilities ];

    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          nemo-with-extensions
          nemo-fileroller # Archive integration
          file-roller # Archive manager backend for nemo-fileroller
          ffmpegthumbnailer # Video thumbnails
        ];

        # Set nemo as default file manager
        xdg.mimeApps.defaultApplications."inode/directory" = "nemo.desktop";
      };
  };
}
