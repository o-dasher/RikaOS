{ lib, ... }:
{
  imports = [
    ./discord.nix
    ./element.nix
    ./email.nix
    ./fluxer.nix
    ./signal.nix
    ./zapfast.nix
  ];

  options.features.social.enable = lib.mkEnableOption "Social features." // {
    default = true;
  };
}
