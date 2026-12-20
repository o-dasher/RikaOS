{
  flake.modules = {
    nixos.gnome-keyring = {
      programs.seahorse.enable = true;
      services.gnome.gnome-keyring.enable = true;
      security.polkit.enable = true;
    };

    homeManager.gnome-keyring =
      {
        osConfig ? null,
        ...
      }:
      {
        services.gnome-keyring.enable = osConfig == null || !osConfig.services.gnome.gnome-keyring.enable;
      };
  };
}
