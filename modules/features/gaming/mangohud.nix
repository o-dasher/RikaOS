{
  flake.aspects.gaming._.mangohud.homeManager = {
    key = "rika.gaming.mangohud";
    programs.mangohud = {
      enable = true;
      settings = {
        preset = 1;
        toggle_hud = "Control_L+Shift_L";
      };
    };
  };
}
