{ inputs, ... }:
{
  flake-file.inputs.artcraft = {
    url = "github:ipeglin/artcraft-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.aspects.multimedia.homeManager = {
    key = "rika.multimedia";
    imports = [
      (
        { pkgs, ... }:
        {
          services.easyeffects.enable = true;

          programs = {
            # Video
            mpv.enable = true;
            obs-studio = {
              enable = true;
              plugins = with pkgs.obs-studio-plugins; [ obs-vaapi ];
            };
          };

          home.packages = with pkgs; [
            # Downloading
            transmission-remote-gtk

            # Video
            kdePackages.kdenlive

            # Drawing
            krita
            inputs.artcraft.packages.${stdenv.hostPlatform.system}.photocraft
          ];
        }
      )
    ];
  };
}
