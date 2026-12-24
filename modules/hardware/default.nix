{ pkgs, ... }: {
  config = {
    # enable microcode updates n stuff
    hardware.enableRedistributableFirmware = true;
    services.fwupd.enable = true;

    # disable debounce in libinput, so you can click fast :D
    environment.etc."libinput/local-overrides.quirks".text = ''
      [Disable Mouse Debouncing]
      MatchUdevType=mouse
      ModelBouncingKeys=1
    '';

    services.udev = {
      packages = [
        # Stop detecting "Wooting System Control" as a joystick
        (pkgs.writeTextDir "lib/udev/rules.d/60-joystick-wooting.rules" ''
          SUBSYSTEM=="input", ATTRS{id/vendor}=="31e3", ATTRS{name}=="Wooting * System Control", ENV{ID_INPUT_JOYSTICK}=""
        '')
        # Allows most WebUSB configurators to work (Wootility, VIA, MCHOSE, Scyrox)
        (pkgs.writeTextDir "lib/udev/rules.d/70-webhid.rules" ''
          KERNEL=="hidraw*", SUBSYSTEM=="hidraw", TAG+="uaccess"
        '')
        # Allows WebUSB for flashing the "Wacom One" series of drawing tablets.
        (pkgs.writeTextDir "lib/udev/rules.d/70-lc87.rules" ''
          SUBSYSTEM=="usb", ATTR{idVendor}=="0ac3", TAG+="uaccess"
        '')
      ];
    };
  };
}
