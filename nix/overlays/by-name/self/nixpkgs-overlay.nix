let
  by-name = (import ../../.by-name.nix).root.outputs;
in
finalPkgs: prevPkgs:
let
  defaultApplied = by-name.overlays.by-name.default.nixpkgs finalPkgs prevPkgs;
  prevPkgsWithDefault = prevPkgs // defaultApplied;
  devApplied = defaultApplied // by-name.overlays.by-name.dev.nixpkgs finalPkgs prevPkgsWithDefault;
  prevPkgsWithDev = prevPkgs // devApplied;
in
devApplied
