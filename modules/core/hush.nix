{ config, inputs, ... }:
{
  imports = [ inputs.hush.nixosModules.default ];
  environment.systemPackages = [ config.hush.package ];
  # hush-activate runs before sysinit.target, before systemd mounts /home,
  # so the user identity and ~/.ssh targets need it mounted in initrd
  fileSystems."/home".neededForBoot = true;
  hush = {
    identityPaths = [ "${config.hj.directory}/.ssh/id_ed25519" ];
    defaultOwner = config.cfg.core.username;
  };
}
