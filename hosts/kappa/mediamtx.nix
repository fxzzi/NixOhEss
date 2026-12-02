{
  config,
  ...
}:
let
  port = 4200;
in
{
  config = {
    age.secrets.publicip.file = ../../secrets/publicip.age;
    networking.firewall = {
      allowedTCPPorts = [ port ];
      allowedUDPPorts = [ port ];
    };
    services.mediamtx = {
      enable = true;
      settings = {
        webrtc = true;
        webrtcAddress = ":${toString port}";
        webrtcLocalUDPAddress = ":${toString port}";
        authInternalUsers = [
          {
            user = "any";
            permissions = [
              {
                action = "read";
                path = "stream";
              }
            ];
          }
          {
            user = "any";
            ips = [
              "127.0.0.1"
              "::1"
            ];
            permissions = [
              {
                action = "publish";
                path = "stream";
              }
            ];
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
    # pass the public ip to mediamtx via env var
    # secret should be in the form MTX_WEBRTCADDITIONALHOSTS=publicip1,publicip2,...
    systemd.services.mediamtx.serviceConfig.EnvironmentFile = "${config.age.secrets.publicip.path}";
  };
}
