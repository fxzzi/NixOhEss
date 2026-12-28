# vendored for ease of use. thanks llakala!
# <https://github.com/llakala/synaptic-standard/blob/986fe35e758f0e2c6fa0f8bc9434c7023d3466fb/demo/recursivelyImport.nix>

{ lib }:

let
  inherit (builtins)
    attrNames
    concatMap
    isPath
    readDir
    readFileType
    ;
  # Partially applied for performance, otherwise suffix is validated every time
  hasNixSuffix = lib.hasSuffix ".nix";

  # See https://github.com/NixOS/nixpkgs/pull/481379
  listNixFilesRecursive =
    folder:
    let
      contents = readDir folder;
    in
    concatMap (
      name:
      if contents.${name} == "directory" then
        listNixFilesRecursive (folder + "/${name}")
      else if hasNixSuffix name then
        [ (folder + "/${name}") ]
      else
        [ ]
    ) (attrNames contents);
in
concatMap (
  elem:
  if isPath elem then
    if readFileType elem == "directory" then
      listNixFilesRecursive elem
    # use toString to prevent a string copy on the path
    else if hasNixSuffix (toString elem) then
      [ elem ]
    else
      [ ]
  else
    # Include inline attrsets
    [ elem ]
)
