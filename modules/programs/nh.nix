{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.cfg.programs.nh;
in
{
  options.cfg.programs.nh.enable = mkEnableOption "nh";
  config = mkIf cfg.enable {
    programs.nh = {
      enable = true;
      flake = "${config.hj.directory}/.config/nixos";
      clean = {
        enable = true;
        dates = "weekly";
        # it only needs to keep what can be shown in the bootloader
        extraArgs = "--keep ${toString config.boot.loader.limine.maxGenerations}";
      };
    };
    # thanks raf!
    # <https://github.com/NotAShelf/nyx/blob/d407b4d6e5ab7f60350af61a3d73a62a5e9ac660/modules/core/common/system/nix/module.nix#L236>
    systemd.services.nh-clean.unitConfig.ConditionACPower = true;
    environment.shellAliases = {
      # rb means rebuild
      rb = "nh os switch";
      rbb = "nh os boot";
    };
    hj.packages = [
      pkgs.dix
      (pkgs.writeShellApplication {
        name = "crb";
        text = ''
          cd "$NH_FLAKE"
          # stash any uncommitted changes
          git pull --rebase --autostash origin main
          # eval all patched inputs
          tack materialize
          nh os boot
        '';
      })

      (pkgs.writeShellApplication {
        name = "evaltime";
        text = ''
          # use current host if one isn't given
          HOST="''${1:-$(hostname)}"
          TIMEFORMAT="%Rs"
          time nix eval \
            "$NH_FLAKE"#nixosConfigurations."$HOST".config.system.build.toplevel \
            --substituters " " \
            --option eval-cache false \
            --raw --read-only >/dev/null
        '';
      })
    ];
  };
}
