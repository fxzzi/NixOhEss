{ lib, config, ... }:
let
  inherit (lib) mkIf mkMerge listToAttrs;
  inherit (config.cfg.core) username;
  inherit (config.hj) directory;

  keys = [
    "github"
    "gitlab"
    "codeberg"
    "rafgit"
  ];
in
mkMerge [
  {
    programs.ssh.extraConfig = ''
      WarnWeakCrypto no-pq-kex
    '';
  }
  (mkIf (username == "faaris") {
    hush.secrets = listToAttrs (
      map (key: {
        name = "ssh-${key}";
        value = {
          file = "${../../secrets/ssh/${key}.age}";
          path = "${directory}/.ssh/${key}";
          # ssh refuses private keys readable by anyone else
          owner = username;
          group = "users";
          mode = "600";
        };
      }) keys
    );
    hj.files = listToAttrs (
      map (key: {
        name = ".ssh/${key}.pub";
        value.source = ../../secrets/ssh/${key}.pub;
      }) keys
    );
  })
]
