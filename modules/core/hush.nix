{
  pkgs,
  config,
  inputs,
  ...
}:
{
  imports = [ inputs.hush.nixosModules.default ];
  hush.package = inputs.hush.packages.${pkgs.stdenv.hostPlatform.system}.default;
  environment.systemPackages = [ config.hush.package ];
  # hush-activate runs before sysinit.target, before systemd mounts /home,
  # so the user identity and ~/.ssh targets need it mounted in initrd
  fileSystems."/home".neededForBoot = true;
  hush.identityPaths = [
    "${config.hj.directory}/.ssh/id_ed25519"
    "/etc/ssh/ssh_host_ed25519_key"
  ];
}
