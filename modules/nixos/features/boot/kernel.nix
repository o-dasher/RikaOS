{
  pkgs,
  lib,
  config,
  ...
}:
let
  cfg = config.features.boot.kernel;
in
{
  options.features.boot.kernel.enable = lib.mkEnableOption "Latest Linux kernel.";

  config = lib.mkIf cfg.enable {
    boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;
  };
}
