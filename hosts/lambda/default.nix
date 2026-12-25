{ pkgs, ... }: {
  config = {
    system.stateVersion = "25.05";
    hj = {
      packages = with pkgs; [
        stremio-linux-shell
        claude-code
        # cemu
      ];
    };
    boot.loader.limine.secureBoot.enable = true;
    # time.timeZone = "Europe/Istanbul";

    environment.sessionVariables = {
      CLAUDE_CONFIG_DIR = "$HOME/.config/claude";
    };
  };
}
