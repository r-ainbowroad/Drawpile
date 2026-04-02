let
  by-name = (import ../../.by-name.nix).root.outputs;
in
flakeArgs@{
  config,
  inputs,
  lib,
  ...
}:
let
  _file = ./flake-module.nix;
in
{
  config._module.args.pkgs = import inputs.nixpkgs {
    config = { };
    overlays = [ config.flake.overlays.self ];
    crossOverlays = [ ];
  };

  config.debug = true;
  config.flake.overlays = by-name.overlays.by-class.nixpkgs;
  config.perSystem =
    perSystemArgs@{
      config,
      pkgs,
      system,
      ...
    }:
    let
      inherit (lib.attrsets)
        concatMapAttrs
        mapAttrs
        optionalAttrs
        ;
      inherit (lib.strings)
        removeSuffix
        ;
    in
    {
      _class = "perSystem";
      inherit _file;

      config._module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        config = { };
        overlays = [ flakeArgs.config.flake.overlays.self ];
        crossOverlays = [ ];
      };
      config.legacyPackages.nixpkgs = lib.attrsets.dontRecurseIntoAttrs pkgs;

      config.packages =
        mapAttrs (name: _package: pkgs.${name}) by-name.packages.by-overlay.default.by-class.nixpkgs or { }
        // {
          default = config.packages.drawpile;
        };

      config.devShells =
        concatMapAttrs (
          name: package:
          let
            name' = removeSuffix "-shell" name;
          in
          optionalAttrs (name' != name) { ${name'} = pkgs.${name}; }
        ) by-name.packages.by-overlay.dev.by-class.nixpkgs or { }
        // {
          default = config.devShells.drawpile;
        };
    };

  config.systems = inputs.nixpkgs.lib.systems.flakeExposed;
}
