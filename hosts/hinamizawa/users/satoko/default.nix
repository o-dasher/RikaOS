_: {
  programs.home-manager.enable = true;
  stylix.image = ../../../../assets/Wallpapers/graduation.png;

  features = {
    terminal.ghostty.enable = true;
    gaming.mangohud.enable = true;
    utilities.trash.enable = true;
    desktop.umbriel.enable = true;
    core.xdg = {
      enable = true;
      portal.enable = true;
    };
  };
}
