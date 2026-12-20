{
  flake.modules.homeManager.minecraft =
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
}
