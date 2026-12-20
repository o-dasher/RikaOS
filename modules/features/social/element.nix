{
  flake.modules.homeManager.element =
    { config, pkgs, ... }:
    {
      programs.element-desktop = {
        enable = true;
        package = config.rika.utils.wrapPackage {
          pkg = pkgs.element-desktop;
          args = [
            "--add-flags"
            "--password-store=gnome-libsecret"
          ];
        };
      };
    };
}
