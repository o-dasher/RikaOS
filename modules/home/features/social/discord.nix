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
      (config.rika.utils.mkAutostartApp { pkg = config.programs.nixcord.finalPackage.discord; })
    ];

    programs.nixcord = {
      enable = true;
      discord = {
        openASAR.enable = false;
        krisp.enable = true;
        vencord.enable = true;
      };
      config.plugins = {
        fakeNitro.enable = true;
        webScreenShareFixes.enable = true;
      };
    };
  };
}
