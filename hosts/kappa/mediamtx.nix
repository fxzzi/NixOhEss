{
  config,
  ...
}:
let
  port = 4200;
in
{
  config = {
    hush.secrets.publicip.file = "${../../secrets/publicip.age}";
    networking.firewall = {
      allowedTCPPorts = [ port ];
      allowedUDPPorts = [ port ];
    };
    services.mediamtx = {
      enable = true;
      settings = {
        rtsp = false;
        rtmp = false;
        hls = false;
        srt = false;
        moq = false;
        webrtc = true;
        webrtcAddress = ":${toString port}";
        webrtcLocalUDPAddress = ":${toString port}";
        authInternalUsers = [
          {
            user = "any";
            permissions = [ { action = "read"; } ];
          }
          {
            user = "any";
            ips = [
              "127.0.0.1"
              "::1"
            ];
            permissions = [ { action = "publish"; } ];
          }
        ];
        paths = {
          stream = {
            alwaysAvailable = true;
            # codecs and track order must match the publisher's (OBS: Opus then H264) or publishing is rejected
            # ffmpeg -loop 1 -framerate 30 -i offline.png \
            #   -f lavfi -i anullsrc=channel_layout=stereo:sample_rate=48000 \
            #   -map 1:a -map 0:v -t 2 -c:v libx264 -profile:v baseline -pix_fmt yuv420p -g 30 -tune stillimage \
            #   -c:a libopus -b:a 32k -shortest -movflags +faststart stream-offline.mp4
            alwaysAvailableFile = "${./stream-offline.mp4}";
          };
        };
        writeQueueSize = 2048;
      };
    };
    hush.templates."mediamtx.env" = {
      content = ''
        MTX_WEBRTCADDITIONALHOSTS=${config.hush.secrets.publicip}
      '';
      restartUnits = [ "mediamtx" ];
    };
    systemd.services.mediamtx = {
      description = "MediaMTX media server";
      serviceConfig.EnvironmentFile = config.hush.templates."mediamtx.env".path;
    };
  };
}
