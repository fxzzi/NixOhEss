{ pkgs, ... }:
{
  config.services = {
    oo7.enable = true;
    # provides the password prompt
    dbus.packages = [ pkgs.gcr_3 ];
  };
}
