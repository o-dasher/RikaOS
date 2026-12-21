{ config, inputs, ... }:
let
  inherit (config) rika;
  inherit (config.flake) aspects;
in
{
  flake.aspects.users._.rika = {
    includes = with aspects; [
      browser
      desktop
      desktop._.umbriel
      development
      editors._.jetbrains._.android-studio
      editors._.jetbrains._.clion
      editors._.jetbrains._.datagrip
      editors._.jetbrains._.rider
      editors._.zed
      gaming
      gaming._.minecraft
      multimedia
      services._.openrgb
      social
      utilities
      utilities._.nemo
      utilities._.study
      utilities._.trash
    ];

    nixos.users.users.rika = {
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

    homeManager =
      { pkgs, ... }:
      {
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
