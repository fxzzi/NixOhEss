let
  faaris = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIhE7wYZ6juPg1uPs8hTJJMjzWVlMB4maX2K7rE9X84I faaris";
  kunzoz = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIrsRN7pAhabnFZfBZC8xxGbqS+hjGDGKlPSDujEHXw+ kunzoz@kunzozPC";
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
    faaris.pubkeys = [ faaris ];
    kunzoz.pubkeys = [ kunzoz ];
  };
  secrets =
    builtins.mapAttrs
      (name: hosts: {
        file = "${name}.age";
        inherit hosts;
        hostFiles = { };
        rekeyed = false;
      })
      {
        publicip = [ "faaris" ];
        # monitor icc profile from Monitors Unboxed
        m27q = [ "faaris" ];
        nix-access-tokens = [
          "faaris"
          "kunzoz"
        ];
        "ssh/github" = [ "faaris" ];
        "ssh/gitlab" = [ "faaris" ];
        "ssh/codeberg" = [ "faaris" ];
        "ssh/rafgit" = [ "faaris" ];
      };
}
