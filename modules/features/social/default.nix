{ config, ... }:
let
  inherit (config.flake) aspects;
in
{
  flake.aspects.social.includes = with aspects.social._; [
    discord
    element
    email
    fluxer
    signal
    zapfast
  ];
}
