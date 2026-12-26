{ config, ... }:
let
  inherit (config) rika;
  inherit (config.flake) aspects;
in
{
  flake.aspects.users._.thiago = {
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

      editors._.neovim._.neovide
      editors._.zed

      productivity._.study

      services._.gnome-keyring

      utilities._.nemo
      utilities._.trash
    ];

    nixos.users.users.thiago = {
      isNormalUser = true;
      openssh.authorizedKeys.keys = [
        rika.sshKeys.rika
        rika.sshKeys.termius_s23
      ];
      extraGroups = [
        "wheel"
        "networkmanager"
        "video"
        "input"
        "render"
        "pipewire"
      ];
    };

    homeManager =
      { pkgs, ... }:
      {
        stylix.image = rika.assets + "/Wallpapers/cirnosunset.jpg";
        programs.imv.enable = true;

        home.packages = with pkgs; [
          bitwarden-desktop
          pwvucontrol
        ];
      };
  };
}
