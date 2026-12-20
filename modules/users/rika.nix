{ config, inputs, ... }:
let
  inherit (config) rika;
  inherit (rika) modules;
in
{
  flake.modules = {
    nixos.user-rika = {
      users.users.rika = {
        isNormalUser = true;
        extraGroups = [
          "wheel"
          "adbusers"
          "transmission"
          "podman"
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

    homeManager.user-rika =
      { pkgs, ... }:
      {
        imports = [
          modules.homeManager.android-studio
          modules.homeManager.browser
          modules.homeManager.clion
          modules.homeManager.datagrip
          modules.homeManager.development
          modules.homeManager.gaming
          modules.homeManager.minecraft
          modules.homeManager.multimedia
          modules.homeManager.nemo
          modules.homeManager.openrgb
          modules.homeManager.rider
          modules.homeManager.social
          modules.homeManager.study
          modules.homeManager.trash
          modules.homeManager.umbriel
          modules.homeManager.utilities
          modules.homeManager.zed
        ];

        stylix.image = rika.assets + "/Wallpapers/luckystar.png";
        programs.imv.enable = true;

        home = {
          sessionVariables.OSU_SDL3 = 1;
          packages = with pkgs; [
            # I love my keyboard.
            vial

            # tools
            bitwarden-desktop
            pwvucontrol

            # gaming
            inputs.nix-gaming.packages.${stdenv.hostPlatform.system}.osu-lazer-bin
            shadps4-qtlauncher
            liborbispkg-pkgtool
          ];
        };
      };
  };
}
