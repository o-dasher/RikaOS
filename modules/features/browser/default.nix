{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake.aspects.browser.includes = [
    aspects.browser._.brave
    aspects.browser._.librewolf
  ];
}
