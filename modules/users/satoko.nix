{ config, ... }:
let
  inherit (config) rika;
  inherit (config.flake) aspects;
in
{
  flake.aspects.users._.satoko = {
    includes = with aspects; [
      cli._.ghostty
      desktop
      desktop._.umbriel
      gaming._.mangohud
      utilities._.trash
    ];

    nixos.users.users.satoko = {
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

    homeManager.stylix.image = rika.assets + "/Wallpapers/graduation.png";
  };
}
