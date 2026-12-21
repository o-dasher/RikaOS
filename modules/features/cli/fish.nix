{ config, ... }:
let
  inherit (config) rika;
in
{
  flake.aspects.cli._.fish.homeManager =
    {
      config,
      lib,
      pkgs,
      osConfig ? null,
      ...
    }:
    {
      programs.fish = {
        enable = true;
        shellAbbrs =
          let
            root = config.rika.utils.configurationRoot;
            update = repo: "nix flake update --flake ${root}/${repo}";
            rebuildCmd =
              if osConfig != null then
                "sudo nixos-rebuild switch --flake ${root}/public"
              else
                "${lib.getExe pkgs.home-manager} switch --flake ${root}/public";
            meh = "${update "private"} && ${rebuildCmd}";
          in
          {
            inherit meh;
            sail = "${lib.getExe pkgs.bash} vendor/bin/sail";
            yay = "${update "public"} && ${meh}";
          }
          // lib.optionalAttrs config.programs.lazygit.enable {
            lg = lib.getExe pkgs.lazygit;
          };
        interactiveShellInit = # fish
          ''
            function launch-bg --description "Launch a program in the background and disown it"
              $argv > /dev/null 2>&1 &
              disown
            end

            function fish_greeting
              echo Welcome (set_color magenta)home(set_color normal) $USER how are you doing today\?
              echo (set_color magenta; date; set_color normal)
              ${lib.getExe pkgs.jp2a} --height=32 --colors ${rika.assets + "/Ascii/rika.jpg"}
            end
          '';
      };
    };
}
