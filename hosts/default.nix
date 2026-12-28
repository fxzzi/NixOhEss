{
  self,
  inputs,
  lib,
}:
let
  inherit (builtins) mapAttrs readDir;
  inherit (lib) filterAttrs nixosSystem;

  # all dirs in ./ are considered hosts.
  hosts = filterAttrs (_: type: type == "directory") (readDir ./.);
in
mapAttrs (
  hostName: _:
  nixosSystem {
    specialArgs = { inherit self inputs hostName; };
    modules = self.lib.recursivelyImport [
      ../modules
      ./${hostName}
    ];
  }
) hosts
