{
  programs.home-manager.enable = true;

  xdg = {
    enable = true;
    mime.enable = true;
    autostart = {
      enable = true;
      readOnly = true;
    };
    portal = {
      enable = true;
      xdgOpenUsePortal = true;
    };
  };
}
