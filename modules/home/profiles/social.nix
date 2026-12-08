{
  lib,
  config,
  ...
}:
let
  cfg = config.profiles.social;
in
{
  options.profiles.social.enable = lib.mkEnableOption "Social profile.";

  config = lib.mkIf cfg.enable {
    features.social = {
      discord.enable = lib.mkDefault true;
      element.enable = lib.mkDefault true;
      email.enable = lib.mkDefault true;
      fluxer.enable = lib.mkDefault true;
      signal.enable = lib.mkDefault true;
      zapfast.enable = lib.mkDefault true;
    };
  };
}
