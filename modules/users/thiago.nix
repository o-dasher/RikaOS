{ config, ... }:
let
  inherit (config) rika;
  inherit (config.flake) aspects;
in
{
  flake.aspects.users._.thiago = {
    includes = with aspects; [
      browser
      desktop
      desktop._.umbriel
      development
      editors._.zed
      utilities
      utilities._.nemo
      utilities._.study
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
