{ lib, ... }:
let
  nixFiles =
    dir: lib.filter (p: lib.hasSuffix ".nix" (toString p)) (lib.filesystem.listFilesRecursive dir);
in
{
  imports = nixFiles ./features ++ nixFiles ./profiles ++ nixFiles ../lib;
}
