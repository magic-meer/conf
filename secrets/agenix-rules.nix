let
  rootRules = import ../agenix-rules.nix;
in
builtins.listToAttrs (map (name: {
  name = builtins.replaceStrings [ "secrets/" ] [ "" ] name;
  value = rootRules.${name};
}) (builtins.attrNames rootRules))
