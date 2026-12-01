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
          stream = { };
        };
        writeQueueSize = 2048;
      };
    };
    # pass the public ip to mediamtx via env var
    # secret should be in the form MTX_WEBRTCADDITIONALHOSTS=publicip1,publicip2,...
    systemd.services.mediamtx.serviceConfig.EnvironmentFile = "${config.age.secrets.publicip.path}";
  };
}
