{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.features.browser.brave;
in
{
  options.features.browser.brave.enable = lib.mkEnableOption "Brave browser.";

  config = lib.mkIf cfg.enable {
    programs.brave = {
      enable = true;
      package = pkgs.brave-origin;
      commandLineArgs = [ "--remote-debugging-port=9222" ];
      extensions = [
        "nngceckbapebfimnlniiiahkandclblb" # Bitwarden
        "eimadpbcbfnmbkopoojfekhnkhdbieeh" # Dark Reader
        "ehdehfcjlmekjdolbbmjgokdfeoocccd" # osu! subdivide nations
      ];
    };

    xdg.autostart.entries = [
      (config.rika.utils.mkAutostartApp { pkg = config.programs.brave.finalPackage; })
    ];
  };
}
