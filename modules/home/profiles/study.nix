{
  pkgs,
  lib,
  config,
  ...
}:
let
  cfg = config.profiles.study;
in
{
  options.profiles.study.enable = lib.mkEnableOption "Study profile.";

  config = lib.mkIf cfg.enable {
    programs = {
      # Documents / PDF
      zathura.enable = true;

      # eBooks
      foliate = {
        enable = true;
        package = config.rika.utils.wrapPackage {
          pkg = pkgs.foliate;
          args = [
            "--set"
            "GDK_BACKEND"
            "x11"
          ];
        };
      };
    };
  };
}
