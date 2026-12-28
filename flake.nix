{
  description = "fazzi's NixOS config";

  outputs =
    { self }:
    let
      inputs = import ./.tack;

      inherit (inputs.nixpkgs) lib legacyPackages;
      inherit (lib) genAttrs packagesFromDirectoryRecursive;

      forAllSystems = f: genAttrs (import inputs.systems) (system: f legacyPackages.${system});
    in
    {
      # our internal lib which has some generators and useful funcs
      lib = import ./lib { inherit lib; };

      nixosConfigurations = import ./hosts { inherit self inputs lib; };

      packages = forAllSystems (
        pkgs:
        packagesFromDirectoryRecursive {
          inherit (pkgs) callPackage;
          directory = ./pkgs;
        }
      );

      hush.manifest = builtins.toJSON (import ./secrets/manifest.nix);

      formatter = forAllSystems (pkgs: pkgs.callPackage ./fmt.nix { });
    };
}
