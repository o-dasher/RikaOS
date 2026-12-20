{
  lib,
  config,
  ...
}:
let
  cfg = config.profiles.browser;
in
{
  # TODO: Remove once confirmed unused in /shared/.config/private - revisit on next flake-update.
  imports = [
    (lib.mkRenamedOptionModule
      [ "profiles" "browser" "brave" "enable" ]
      [ "features" "browser" "brave" "enable" ]
    )
    (lib.mkRenamedOptionModule
      [ "profiles" "browser" "librewolf" "enable" ]
      [ "features" "browser" "librewolf" "enable" ]
    )
  ];

  options.profiles.browser.enable = lib.mkEnableOption "Browser profile.";

  config = lib.mkIf cfg.enable {
    features.browser = {
      brave.enable = lib.mkDefault true;
      librewolf.enable = lib.mkDefault true;
    };
  };
}
