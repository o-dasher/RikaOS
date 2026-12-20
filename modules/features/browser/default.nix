{ config, ... }:
let
  inherit (config.rika) modules;
in
{
  flake.modules.homeManager.browser.imports = [
    modules.homeManager.brave
    modules.homeManager.librewolf
  ];
}
