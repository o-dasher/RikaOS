{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake.aspects.gaming._.steam = {
    includes = [ aspects.gaming ];

    nixos =
      { pkgs, ... }:
      {
        programs.steam = {
          enable = true;
          remotePlay.openFirewall = true;
          protontricks.enable = true;
          extraCompatPackages = with pkgs; [
            proton-cachyos-bin
            proton-ge-bin
          ];
          extraPackages = [ pkgs.pulseaudio ];
          gamescopeSession = {
            enable = true;
            steamArgs = [
              "-console"
              "-tenfoot"
              "-pipewire-dmabuf"
            ];
          };
        };
      };

    homeManager =
      {
        config,
        pkgs,
        osConfig ? null,
        ...
      }:
      let
        steamPackage = if osConfig != null then osConfig.programs.steam.package else pkgs.steam;
      in
      {
        xdg.autostart.entries = [
          (config.rika.utils.mkAutostartApp {
            pkg = steamPackage;
            args = "-silent";
          })
        ];
      };
  };
}
