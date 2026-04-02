rec {
  lib =
    let
      inherit (builtins)
        head
        mapAttrs
        listToAttrs
        match
        pathExists
        readDir
        ;
      inherit (finalLib.attrs)
        concatMapAttrsToList
        filterAttrs
        removeNullAttrs
        ;
      inherit (finalLib.by-name)
        readDirOverlays
        readOverlaysDir
        ;
      inherit (finalLib.filesystem)
        dirEntryIsDirectory
        ;
      inherit (finalLib.lists)
        singleton
        ;
      inherit (finalLib.null)
        filterNullable
        mapNullable
        ;
      inherit (finalLib.strings)
        removeNixOverlaySuffix
        ;

      finalLib = parent.lib or { } // mapAttrs (name: value: parent.lib.${name} or { } // value) lib;

      lib.by-name.readDirOverlays =
        path:
        listToAttrs (
          concatMapAttrsToList (
            baseName: type:
            let
              class = removeNixOverlaySuffix baseName;
              overlayPath = path + "/${baseName}";
            in
            if isNull class then
              [ ]
            else
              singleton {
                name = class;
                value = import overlayPath;
              }
          ) (readDir path)
        );
      lib.by-name.readOverlaysDir =
        path:
        removeNullAttrs {
          by-name = mapNullable (
            path':
            mapAttrs (baseName: type: readDirOverlays (path' + "/${baseName}")) (
              filterAttrs dirEntryIsDirectory (readDir path')
            )
          ) (filterNullable pathExists (path + "/by-name"));
        };

      lib.strings.removeNixOverlaySuffix =
        baseName: mapNullable head (match ''(.*)-overlay\.nix'' baseName);
    in
    finalLib;
  outputs =
    let
      inherit (builtins)
        intersectAttrs
        mapAttrs
        ;
      inherit (lib.attrs)
        filterAttrs
        transposeAttrs
        ;
      inherit (lib.null)
        mapNullable
        ;
      defaultOutputs.by-name = mapAttrs (
        overlayName: packages:
        intersectAttrs packages.by-class {
          nixpkgs =
            finalPkgs: prevPkgs:
            let
              inherit (finalPkgs) callPackage;
            in
            mapAttrs (packageName: package: callPackage package { }) packages.by-class.nixpkgs;
        }
      ) root.outputs.packages.by-overlay;
      dirOutputs = lib.by-name.readOverlaysDir path;
    in
    defaultOutputs
    // dirOutputs
    // rec {
      by-class = mapNullable transposeAttrs by-name;
      by-name =
        defaultOutputs.by-name
        // mapAttrs (
          overlayName: overlayClasses: defaultOutputs.by-name.${overlayName} or { } // overlayClasses
        ) dirOutputs.by-name;
    };
  parent = import ../.by-name.nix;
  path = ./.;
  root = parent.root or parent;
}
