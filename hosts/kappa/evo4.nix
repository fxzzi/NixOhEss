{
  inputs,
  pkgs,
  ...
}:
let
  alsa-ucm-conf' = pkgs.alsa-ucm-conf.overrideAttrs {
    version = "0-unstable-${builtins.substring 0 7 inputs._meta.alsa-ucm-conf.rev}";
    src = inputs.alsa-ucm-conf;
  };

  extraEnv.ALSA_CONFIG_UCM2 = "${alsa-ucm-conf'}/share/alsa/ucm2";
in
{
  config = {
    # save the EVO4 options in ALSA, including mic gain, phantom power, etc.
    hardware.alsa.enablePersistence = true;
    services.pipewire.wireplumber.extraConfig = {
      "9-audient-evo4" = {
        "monitor.alsa.rules" = [
          {
            matches = [
              {
                "alsa.card_name" = "EVO4";
                "media.class" = "Audio/Source/Internal";
              }
              {
                "alsa.card_name" = "EVO4";
                "media.class" = "Audio/Sink/Internal";
              }
            ];
            actions.update-props = {
              # decrease priority of the raw hardware devices
              # without this, our rnnoise source tries to attach
              # directly to this sink instead of our 1-ch mic.
              "priority.session" = 0;
            };
          }
          {
            # disable nodes that i don't use
            matches = [
              { "node.description" = "~EVO4 Loopback.*"; }
              { "node.description" = "EVO4 Mic 2 / Line 2"; }
            ];
            actions.update-props = {
              "node.disabled" = true;
            };
          }
        ];
      };
    };
    # use patched UCM conf
    systemd.user.services = {
      pipewire.environment = extraEnv;
      wireplumber.environment = extraEnv;
    };
  };
}
