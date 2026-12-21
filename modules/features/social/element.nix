{
  flake.aspects.social._.element.homeManager = {
    key = "rika.social.element";
    imports = [
      (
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
        }
      )
    ];
  };
}
