{
  lib,
  config,
  hostName,
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkForce
    mkIf
    getExe'
    ;
  cfg = config.cfg.services.syncthing;
  systemctl = getExe' config.systemd.package "systemctl";
in
{
  options.cfg.services.syncthing.enable = mkEnableOption "Syncthing";
  config = mkIf cfg.enable {
    services.syncthing = {
      enable = true;
      # avoid using slow relays
      openDefaultPorts = true;
      dataDir = config.hj.directory;
      group = "users";
      user = config.cfg.core.username;
      settings = {
        devices = {
          "kappa".id = "XLI5OMS-7DDAHH3-N4WSXUV-T7VDUT2-BOB6G6V-7C44VO6-EDFGUA2-KOLUEQT";
          "lambda".id = "LLUHUU4-AY7D7DI-6NPBBWJ-2RTPT67-PHXH23H-3RPVPIF-2CEEDW2-DJZPMAD";
          "fazphone".id = "A2ZG4GC-TYBKZUK-AC7OMOA-PEAGL47-IJHK3OG-YU3SL4O-WJZTV54-EUIVXQM";
        };
        folders = {
          "music" = {
            id = "music";
            label = "Music";
            path = "~/Music";
            # kappa is the main device, so send music to others and don't receive
            # the other devices can send and receive between each other though.
            type = if hostName == "kappa" then "sendonly" else "sendreceive";
            devices = [
              "kappa"
              "lambda"
              "fazphone"
            ];
            ignorePatterns = [
              ".thumbnails"
              ".database_uuid"
              ".nomedia"
            ];
          };
        };
      };
    };
    # Delay syncthing to after boot, to speed up boot
    systemd.services.syncthing-init = {
      wantedBy = mkForce [ "default.target" ];
      after = mkForce [
        "syncthing.service"
        "default.target"
      ];
      unitConfig.ConditionACPower = true;
    };

    # only sync on laptops whilst plugged in
    systemd.services.syncthing.unitConfig.ConditionACPower = true;
    services.udev.extraRules = mkIf config.cfg.core.isLaptop ''
      SUBSYSTEM=="power_supply", ATTR{type}=="Mains", ATTR{online}=="0", RUN+="${systemctl} --no-block stop syncthing.service"
      SUBSYSTEM=="power_supply", ATTR{type}=="Mains", ATTR{online}=="1", RUN+="${systemctl} --no-block start syncthing.service syncthing-init.service"
    '';
  };
}
