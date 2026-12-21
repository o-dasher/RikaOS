{
  flake.aspects.services._.gnome-keyring = {
    nixos = {
      key = "rika.services.gnome-keyring.nixos";
      programs.seahorse.enable = true;
      services.gnome.gnome-keyring.enable = true;
      security.polkit.enable = true;
    };

    homeManager = {
      key = "rika.services.gnome-keyring.home";
      imports = [
        (
          {
            osConfig ? null,
            ...
          }:
          {
            services.gnome-keyring.enable = osConfig == null || !osConfig.services.gnome.gnome-keyring.enable;
          }
        )
      ];
    };
  };
}
