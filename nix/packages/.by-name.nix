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
        transposeAttrs
        ;
      inherit (finalLib.by-name)
        readDirPackages
        readPackagesDir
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
        removeNixPackageSuffix
        ;

      finalLib = parent.lib or { } // mapAttrs (name: value: parent.lib.${name} or { } // value) lib;

      lib.by-name.readDirPackages =
        path:
        listToAttrs (
          concatMapAttrsToList (
            baseName: type:
            let
              class = removeNixPackageSuffix baseName;
              packagePath = path + "/${baseName}";
            in
            if isNull class then
              [ ]
            else
              singleton {
                name = class;
                value = packagePath;
              }
          ) (readDir path)
        );
      lib.by-name.readPackagesDir =
        path:
        removeNullAttrs rec {
          by-class = mapNullable transposeAttrs by-name;
          by-name = mapNullable (
            path':
            mapAttrs (baseName: type: readDirPackages (path' + "/${baseName}")) (
              filterAttrs dirEntryIsDirectory (readDir path')
            )
          ) (filterNullable pathExists (path + "/by-name"));
          by-overlay = mapNullable (
            overlaysPath:
            removeNullAttrs (
              mapAttrs (
                baseName: type:
                if dirEntryIsDirectory baseName type then
                  (import (overlaysPath + "/${baseName}/.by-name.nix")).outputs
                else
                  null
              ) (readDir overlaysPath)
            )
          ) (filterNullable pathExists (path + "/by-overlay"));
        };

      lib.strings.removeNixPackageSuffix =
        baseName: mapNullable head (match ''(.*)-package\.nix'' baseName);
    in
    finalLib;
  outputs = lib.by-name.readPackagesDir path;
  parent = import ../.by-name.nix;
  path = ./.;
  root = parent.root or parent;
}
