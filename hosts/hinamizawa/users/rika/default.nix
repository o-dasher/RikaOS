{
  pkgs,
  inputs,
  ...
}:
{
  stylix.image = ../../../../assets/Wallpapers/luckystar.png;
  programs.imv.enable = true;

  home = {
    sessionVariables.OSU_SDL3 = 1;
    packages =
      with pkgs;
      [
        # I love my keyboard.
        vial

        # tools
        bitwarden-desktop
        pwvucontrol

        # gaming
        shadps4-qtlauncher
        liborbispkg-pkgtool
      ]
      ++ [ inputs.nix-gaming.packages.${pkgs.stdenv.hostPlatform.system}.osu-lazer-bin ];
  };

  profiles = {
    browser.enable = true;
    development.enable = true;
    gaming.enable = true;
    multimedia.enable = true;
    social.enable = true;
    study.enable = true;
    utilities.enable = true;
  };

  features = {
    desktop.umbriel.enable = true;
    gaming.minecraft.enable = true;
    editors = {
      zed.enable = true;
      jetbrains = {
        enable = true;
        android-studio.enable = true;
        datagrip.enable = true;
        rider.enable = true;
        clion.enable = true;
      };
    };
    utilities = {
      nemo.enable = true;
      trash.enable = true;
    };
  };
}
