{
  config,
  inputs,
  pkgs,
  ...
}:
{
  config = {
    hush.secrets.nix-access-tokens.file = "${../../secrets/nix-access-tokens.age}";

    nix = {
      # `!include` silently skips the file if it is missing
      extraOptions = ''
        !include ${config.hush.secrets.nix-access-tokens.path}
      '';
      package = pkgs.nixVersions.latest;
      channel.enable = false; # we use le flakes
      # run builds at idle priority so they don't make the desktop/games laggy
      daemonCPUSchedPolicy = "idle";
      daemonIOSchedClass = "idle";
      registry = {
        nixpkgs.flake = inputs.nixpkgs;
        azzipkgs.flake = inputs.azzipkgs;
      };
      settings = {
        experimental-features = [
          "nix-command"
          "flakes"
          "auto-allocate-uids"
        ];
        # builds get uids on demand instead of using the nixbld users
        auto-allocate-uids = true;
        auto-optimise-store = true; # save some storage space
        warn-dirty = false;
        keep-going = true; # finish the other builds if one fails
        allow-import-from-derivation = false; # don't allow IFD, they're slow asf
        use-xdg-base-directories = true; # clean up ~
        allowed-users = [ "@wheel" ];
        trusted-users = [ "@wheel" ];
        flake-registry = "";
      };
    };
    nixpkgs = {
      config = {
        allowUnfree = true; # not too fussed as long as app works on linux tbh
      };
      overlays = [ inputs.azzipkgs.overlays.default ];
    };

    # remove useless docs .desktop
    documentation.nixos.enable = false;
  };
}
