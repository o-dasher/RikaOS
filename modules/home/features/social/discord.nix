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
      discord.electron = {
        enable = true;
        clientMod = "vencord";
        krisp.enable = true;
        openASAR.enable = false;
      };
      config.plugins = {
        fakeNitro.enable = true;
        webScreenShareFixes.enable = true;
      };
    };
  };
}
