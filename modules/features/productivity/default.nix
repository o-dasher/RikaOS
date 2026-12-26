{
  flake.aspects.productivity.homeManager = {
    key = "rika.productivity";
    imports = [
      (
        { pkgs, ... }:
        {
          home.packages = with pkgs; [
            # Video
            kdePackages.kdenlive

            # Drawing
            krita
          ];
        }
      )
    ];
  };
}
