{
  lib,
}:
{
  generators = import ./generators { inherit lib; };
  recursivelyImport = import ./recursivelyImport.nix { inherit lib; };
  mkGraphicalService = import ./mkGraphicalService.nix lib;
}
