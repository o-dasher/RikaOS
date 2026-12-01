{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.features.utilities.nemo;
in
{
  options.features.utilities.nemo.enable = lib.mkEnableOption "Nemo file manager.";

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      nemo-with-extensions
      nemo-fileroller # Archive integration
      file-roller # Archive manager backend for nemo-fileroller
      ffmpegthumbnailer # Video thumbnails
    ];

    # Set nemo as default file manager
    xdg.mimeApps.defaultApplications."inode/directory" = "nemo.desktop";
  };
}
