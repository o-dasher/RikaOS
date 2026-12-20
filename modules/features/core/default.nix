{ config, ... }:
let
  inherit (config.rika) modules;
in
{
  flake.modules = {
    nixos = {
      base.imports = [
        modules.generic.rika-utils
        modules.nixos.audio
        modules.nixos.colmena
        modules.nixos.core
        modules.nixos.kernel
        modules.nixos.limine
        modules.nixos.nix
        modules.nixos.secrets
        modules.nixos.system-cleanup
        modules.nixos.theme
      ];

      core =
        { pkgs, ... }:
        {
          users.defaultUserShell = pkgs.fish;
          time.timeZone = "America/Porto_Velho";
          i18n.defaultLocale = "en_US.UTF-8";
          console.keyMap = "br-abnt2";

          programs = {
            fish.enable = true;
            neovim = {
              enable = true;
              defaultEditor = true;
            };
          };
        };
    };

    homeManager.base = {
      imports = [
        modules.generic.rika-utils
        modules.homeManager.nix
        modules.homeManager.secrets
        modules.homeManager.system-cleanup
        modules.homeManager.theme
        modules.homeManager.xdg
      ];

      fonts.fontconfig.enable = true;
    };
  };
}
