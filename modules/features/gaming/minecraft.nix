{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake.aspects.gaming._.minecraft = {
    includes = [ aspects.gaming ];

    homeManager =
      { pkgs, ... }:
      {
        programs.prismlauncher = {
          enable = true;
          package = pkgs.prismlauncher.override {
            jdks = with pkgs; [
              temurin-jre-bin-25
              temurin-jre-bin-21
              temurin-jre-bin-17
              temurin-jre-bin-8
            ];
          };
        };
      };
  };
}
