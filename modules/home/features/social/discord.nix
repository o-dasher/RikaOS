{
  lib,
  config,
  ...
}:
let
  cfg = config.features.social.discord;
in
{
  options.features.social.discord.enable = lib.mkEnableOption "Discord.";

  config = lib.mkIf cfg.enable {
    xdg.autostart.entries = [
      (config.rika.utils.mkAutostartApp { pkg = config.programs.nixcord.finalPackage.phoenix; })
    ];

    programs.nixcord = {
      enable = true;
      config.plugins.sunbird.fakenitro.enable = true;
      discord.phoenix = {
        enable = true;
        clientMod = "sunbird";
      };
    };
  };
}
