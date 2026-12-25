{ lib, config, ... }:
let
  inherit (lib)
    genAttrs'
    mkIf
    mkMerge
    nameValuePair
    ;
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
    hush.secrets = genAttrs' keys (
      key:
      nameValuePair "ssh/${key}" {
        file = "${../../secrets/ssh/${key}.age}";
        path = "${directory}/.ssh/${key}";
      }
    );
    hj.files = genAttrs' keys (
      key: nameValuePair ".ssh/${key}.pub" { source = ../../secrets/ssh/${key}.pub; }
    );
  })
]
