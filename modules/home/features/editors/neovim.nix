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
  options.features.editors.neovim = {
    enable = lib.mkEnableOption "Neovim.";
    neovide.enable = lib.mkEnableOption "Neovide.";
  };

  config = lib.mkIf cfg.enable {
    programs = {
      lazygit.enable = true;
      neovide.enable = cfg.neovide.enable;
    };

    home.packages = [
      (import ../../../../flakes/neovim/package.nix {
        inherit (inputs) mnw;
        inherit pkgs;
      })
    ]
    ++ lib.optionals cfg.neovide.enable [ pkgs.source-code-pro ];
  };
}
