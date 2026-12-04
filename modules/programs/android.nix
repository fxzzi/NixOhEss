{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.cfg.programs.adb;
in
{
  options.cfg.programs.adb.enable = mkEnableOption "adb";
  config = mkIf cfg.enable {
    hj = {
      packages = with pkgs; [
        android-tools
        (symlinkJoin {
          name = "scrcpy";
          paths = [ scrcpy ];
          postBuild = ''
            unlink $out/share/applications/scrcpy.desktop
            unlink $out/share/applications/scrcpy-console.desktop
          '';
        })
      ];
    };
    environment = {
      shellAliases =
        let
          webcam =
            fps: ''
              scrcpy --video-source=camera --camera-facing=back --camera-size=1920x1080 \
              --camera-fps=${toString fps} --video-codec=h265 \
              --video-encoder=c2.qti.hevc.encoder --video-bit-rate=20M --no-audio \
              --v4l2-sink=/dev/video0'';
        in
        {
          webcam = webcam 30;
          webcam60 = webcam 60;
        };
    };
  };
}
