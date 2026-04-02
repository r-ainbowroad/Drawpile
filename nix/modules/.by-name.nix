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
        readDirModules
        readModulesDir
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
        removeNixModuleSuffix
        ;

      finalLib = parent.lib or { } // mapAttrs (name: value: parent.lib.${name} or { } // value) lib;

      lib.by-name.readDirModules =
        path:
        listToAttrs (
          concatMapAttrsToList (
            baseName: type:
            let
              class = removeNixModuleSuffix baseName;
              modulePath = path + "/${baseName}";
            in
            if isNull class then
              [ ]
            else
              singleton {
                name = class;
                value = {
                  _class = class;
                  _file = modulePath;
                  imports = [ modulePath ];
                };
              }
          ) (readDir path)
        );
      lib.by-name.readModulesDir =
        path:
        removeNullAttrs {
          by-name = mapNullable (
            path':
            mapAttrs (baseName: type: readDirModules (path' + "/${baseName}")) (
              filterAttrs dirEntryIsDirectory (readDir path')
            )
          ) (filterNullable pathExists (path + "/by-name"));
        };

      lib.strings.removeNixModuleSuffix =
        baseName: mapNullable head (match ''(.*)-module\.nix'' baseName);
    in
    finalLib;
  outputs = lib.by-name.readModulesDir path;
  parent = import ../.by-name.nix;
  path = ./.;
  root = parent.root or parent;
}
