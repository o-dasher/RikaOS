{ config, ... }:
let
  inherit (config.rika) modules;
in
{
  flake.modules.homeManager.social.imports = [
    modules.homeManager.discord
    modules.homeManager.element
    modules.homeManager.email
    modules.homeManager.fluxer
    modules.homeManager.signal
    modules.homeManager.zapfast
  ];
}
