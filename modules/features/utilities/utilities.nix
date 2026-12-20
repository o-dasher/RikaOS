{
  flake.modules.homeManager.utilities =
    { pkgs, ... }:
    {
      programs = {
        htop.enable = true;
        yazi = {
          enable = true;
          shellWrapperName = "y";
        };
      };

      home.packages = with pkgs; [
        # webcam
        scrcpy
        # general
        gdu
        czkawka
        unzip
        psmisc
        # monitor
        mission-center
        lm_sensors
      ];
    };
}
