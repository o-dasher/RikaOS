{ lib, ... }:
{
  options.features.social.enable = lib.mkEnableOption "Social features." // {
    default = true;
  };
}
