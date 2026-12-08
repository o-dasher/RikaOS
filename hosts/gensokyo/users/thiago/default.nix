{
  pkgs,
  ...
}:
{
  stylix.image = ../../../../assets/Wallpapers/cirnosunset.jpg;
  programs.imv.enable = true;

  home.packages = with pkgs; [
    bitwarden-desktop
    pwvucontrol
  ];

  profiles = {
    browser.enable = true;
    development.enable = true;
    study.enable = true;
    utilities.enable = true;
  };

  features = {
    desktop.umbriel.enable = true;
    editors.zed.enable = true;
    utilities = {
      nemo.enable = true;
      trash.enable = true;
    };
  };
}
