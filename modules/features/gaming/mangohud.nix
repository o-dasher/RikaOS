{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake.aspects.gaming._.mangohud = {
    includes = [ aspects.gaming ];

    homeManager = {
      key = "rika.gaming.mangohud";
      programs.mangohud = {
        enable = true;
        settings = {
          preset = 1;
          toggle_hud = "Control_L+Shift_L";
        };
      };
    };
  };
}
