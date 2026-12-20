{ config, ... }:
let
  inherit (config) rika;
  inherit (rika) modules;
in
{
  flake.modules = {
    nixos.user-thiago = {
      users.users.thiago = {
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
    };

    homeManager.user-thiago =
      { pkgs, ... }:
      {
        imports = [
          modules.homeManager.browser
          modules.homeManager.development
          modules.homeManager.nemo
          modules.homeManager.study
          modules.homeManager.trash
          modules.homeManager.umbriel
          modules.homeManager.utilities
          modules.homeManager.zed
        ];

        stylix.image = rika.assets + "/Wallpapers/cirnosunset.jpg";
        programs.imv.enable = true;

        home.packages = with pkgs; [
          bitwarden-desktop
          pwvucontrol
        ];
      };
  };
}
