{ system ? null, ... }:
import ./flake-compat.nix {
  copySourceTreeToStore = false;
  src = ../.;
  system =
    let
      inherit (builtins) isNull;
      system' = if isNull system then builtins.currentSystem or null else system;
    in
    if isNull system' then "unknown-system" else system';
}
