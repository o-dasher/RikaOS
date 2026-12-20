{
  lib,
  config,
  pkgs,
  nixCaches,
  osConfig ? null,
  ...
}:
let
  cfg = config.features.core.nix;
  isStandalone = osConfig == null;
  hasUserTokens = config.age.secrets ? nix-access-tokens;
in
{
  options.features.core.nix.enable = lib.mkEnableOption "Nix configuration and tools." // {
    default = true;
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      (lib.mkIf (isStandalone || hasUserTokens) {
        nix = {
          package = lib.mkDefault (
            if isStandalone then pkgs.lixPackageSets.stable.lix else osConfig.nix.package
          );
          extraOptions = config.rika.utils.nixAccessTokens;
          settings = lib.mkIf isStandalone nixCaches;
        };
      })
      (lib.mkIf isStandalone {
        programs = {
          home-manager.enable = true;
          nh = {
            enable = true;
            flake = "${config.rika.utils.configurationRoot}/private";
            clean = {
              enable = true;
              extraArgs = "--keep 4 --keep-since 8d";
            };
          };
        };
      })
    ]
  );
}
