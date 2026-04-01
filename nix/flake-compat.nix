import (
  let
    flake-compat-node = flakeLockFile.nodes.${flakeLockFile.nodes.root.inputs.flake-compat};
    flakeLockFile = builtins.fromJSON (builtins.readFile ../flake.lock);
  in
  if flake-compat-node.locked.type == "git" then
    builtins.fetchGit {
      inherit (flake-compat-node.locked) url ref rev;
    }
  else
    builtins.fetchTarball {
      inherit (flake-compat-node.locked) url;
      sha256 = flake-compat-node.locked.narHash;
    }
)
