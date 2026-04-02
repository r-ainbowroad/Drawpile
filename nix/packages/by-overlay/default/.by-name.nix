rec {
  inherit (parent) lib;
  outputs = lib.by-name.readPackagesDir path;
  parent = import ../../.by-name.nix;
  path = ./.;
  root = parent.root;
}
