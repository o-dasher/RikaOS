{
  pkgs,
  config,
  lib,
  inputs,
  ...
}:
let
  cfg = config.features.editors.neovim;
in
{
  options.features.editors.neovim.enable = lib.mkEnableOption "Neovim.";

  config = lib.mkIf cfg.enable {
    programs = {
      lazygit.enable = true;
      neovide.enable = true;
    };

    home.packages = [
      pkgs.source-code-pro
      (import ../../../../flakes/neovim/package.nix {
        inherit (inputs) mnw;
        inherit pkgs;
      })
    ];
  };
}
