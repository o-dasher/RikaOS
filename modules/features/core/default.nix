{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake.aspects.core = {
    includes = with aspects; [
      audio
      boot._.kernel
      boot._.limine
      core._.colmena
      core._.nix
      core._.secrets
      core._.system-cleanup
      core._.utils
      core._.xdg
      desktop._.theme
    ];

    nixos =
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

    homeManager.fonts.fontconfig.enable = true;
  };
}
