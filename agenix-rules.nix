let
  meher = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFLcaoLYBulPgCFGtd23cUE2Xsv1iVRSJdLz3VgqzS21 meher@jinnnn";
  jinnnn = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIB37FH1t0LLZ5Dy9Y8X/0vKaxvxPjMf4u9iXchsA5pUr root@jinnnn";
in {
  "secrets/github-mcp-token.age".publicKeys = [ meher jinnnn ];
  "secrets/kaggle-mcp-token.age".publicKeys = [ meher jinnnn ];
  "secrets/meher-default-pass.age".publicKeys = [ meher jinnnn ];
  "secrets/nix-access-tokens.age".publicKeys = [ meher jinnnn ];
  "secrets/syncthing-pass.age".publicKeys = [ meher jinnnn ];
}
