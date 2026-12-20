{ config, ... }:
let
  inherit (config) rika;
  inherit (rika) modules;
in
{
  flake.modules = {
    nixos.user-satoko = {
      users.users.satoko = {
        isNormalUser = true;
        extraGroups = [
          "networkmanager"
          "video"
          "dialout"
          "input"
          "render"
          "libvirtd"
          "gamemode"
          "pipewire"
        ];
      };
    };

    homeManager.user-satoko = {
      imports = [
        modules.homeManager.ghostty
        modules.homeManager.mangohud
        modules.homeManager.trash
        modules.homeManager.umbriel
      ];

      stylix.image = rika.assets + "/Wallpapers/graduation.png";
    };
  };
}
