let
  kappa = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE5nYcFyV3319s+34IMUDTu8g04H0yjPHQwmhIOKI1GD root@kappa";
  faaris = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIhE7wYZ6juPg1uPs8hTJJMjzWVlMB4maX2K7rE9X84I faaris";
  kunzoz = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIrsRN7pAhabnFZfBZC8xxGbqS+hjGDGKlPSDujEHXw+ kunzoz@kunzozPC";

  secret = file: hosts: {
    inherit file hosts;
    hostFiles = { };
    rekeyed = false;
  };
in
{
  version = 2;
  storage = "secrets";
  master = {
    recipients = [ faaris ];
    identities = [ "~/.ssh/id_ed25519" ];
  };
  generators = { };
  hosts = {
    kappa.pubkeys = [ kappa ];
    faaris.pubkeys = [ faaris ];
    kunzoz.pubkeys = [ kunzoz ];
  };
  secrets = {
    publicip = secret "publicip.age" [ "kappa" ];
    # monitor icc profile from Monitors Unboxed
    m27q = secret "mub-M27Q_v1.icm.age" [ "kappa" ];
    nix-access-tokens = secret "nix-access-tokens.age" [
      "faaris"
      "kunzoz"
    ];
  }
  // builtins.listToAttrs (
    map
      (key: {
        name = "ssh-${key}";
        value = secret "ssh/${key}.age" [ "faaris" ];
      })
      [
        "github"
        "gitlab"
        "codeberg"
        "rafgit"
        "aur"
        "archlinux-gitlab"
      ]
  );
}
