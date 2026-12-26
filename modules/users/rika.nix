{ config, inputs, ... }:
let
  inherit (config) rika;
  inherit (config.flake) aspects;
in
{
  flake.aspects.users._.rika = {
    includes = with aspects; [
      ai

      browser._.brave
      browser._.librewolf

      cli._.fish
      cli._.ghostty
      cli._.hyfetch

      core._.secrets._.development

      desktop._.umbriel

      development._.direnv
      development._.git

      editors._.jetbrains._.android-studio
      editors._.jetbrains._.clion
      editors._.jetbrains._.datagrip
      editors._.jetbrains._.rider
      editors._.neovim._.neovide
      editors._.zed

      gaming._.heroic
      gaming._.mangohud
      gaming._.minecraft
      gaming._.steam

      multimedia._.melba

      productivity._.artcraft
      productivity._.study

      services._.gnome-keyring
      services._.openrgb

      social._.discord
      social._.element
      social._.email
      social._.fluxer
      social._.signal
      social._.zapfast

      utilities._.nemo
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
            hydralauncher
            shadps4-qtlauncher
            liborbispkg-pkgtool
          ];
        };
      };
  };
}
