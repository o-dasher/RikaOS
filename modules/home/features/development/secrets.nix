{
  lib,
  config,
  ...
}:
let
  cfg = config.features.development.secrets;
  hasGeminiKey = config.age.secrets ? gemini-api-key;
  geminiKeyPath = config.age.secrets.gemini-api-key.path;
in
{
  options.features.development.secrets.enable = lib.mkEnableOption "User secrets integration.";

  config = lib.mkIf (cfg.enable && hasGeminiKey) {
    home.sessionVariablesExtra = ''
      if [ -r "${geminiKeyPath}" ]; then
        export GEMINI_API_KEY="$(cat "${geminiKeyPath}")"
      fi
    '';

    programs.fish.interactiveShellInit = # fish
      ''
        if test -r "${geminiKeyPath}"
          set -gx GEMINI_API_KEY (string trim < "${geminiKeyPath}")
        end
      '';
  };
}
