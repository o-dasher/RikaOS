{
  lib,
  config,
  ...
}:
let
  cfg = config.features.browser.librewolf;
in
{
  options.features.browser.librewolf.enable = lib.mkEnableOption "LibreWolf browser.";

  config = lib.mkIf cfg.enable {
    programs.librewolf = {
      enable = true;
      settings."privacy.resistFingerprinting.letterboxing" = false;
      policies = {
        SearchEngines = {
          Default = "Google";
          Add = [
            {
              Name = "Google";
              URLTemplate = "https://www.google.com/search?q={searchTerms}";
              Method = "GET";
              IconURL = "https://www.google.com/favicon.ico";
              Alias = "@g";
            }
          ];
        };
        ExtensionSettings =
          builtins.mapAttrs
            (_: slug: {
              installation_mode = "force_installed";
              install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
            })
            {
              "uBlock0@raymondhill.net" = "ublock-origin";
              "addon@darkreader.org" = "darkreader";
              "{446900e4-71c2-419f-a6a7-df9c091e268b}" = "bitwarden-password-manager";
            };
      };
    };
  };
}
