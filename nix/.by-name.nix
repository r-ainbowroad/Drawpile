let
  inherit (builtins)
    attrNames
    concatMap
    filter
    head
    isNull
    listToAttrs
    map
    mapAttrs
    match
    partition
    pathExists
    zipAttrsWith
    ;
  inherit (lib.attrs)
    filterAttrs
    mapAttrsToList
    ;
  inherit (lib.null)
    mapNullable
    ;
  inherit (lib.filesystem)
    dirEntryIsDirectory
    removeDirRegularFiles
    ;
  inherit (lib.strings)
    removeRegularFileSuffix
    ;

  lib.attrs.concatMapAttrsToList = f: attrs: concatMap (name: f name attrs.${name}) (attrNames attrs);

  # taken from Nixpkgs lib
  # why is this not a builtin?
  lib.attrs.filterAttrs =
    predicate: attrs:
    removeAttrs attrs (filter (name: !predicate name attrs.${name}) (attrNames attrs));

  lib.attrs.makeNameValuePair = name: value: { inherit name value; };

  lib.attrs.mapAttrsToList = f: attrs: map (name: f name attrs.${name}) (attrNames attrs);

  lib.attrs.partitionAttrs =
    predicate: attrs:
    let
      namesPartitions = partition (name: predicate name attrs.${name}) (attrNames attrs);
    in
    {
      right = removeAttrs attrs namesPartitions.wrong;
      wrong = removeAttrs attrs namesPartitions.right;
    };

  lib.attrs.removeNullAttrs =
    attrs:
    removeAttrs attrs (filter (name: isNull attrs.${name}) (attrNames attrs));

  lib.attrs.transposeAttrs =
    attrs_j-attrs_i:
    zipAttrsWith (j: attr_i-list: listToAttrs attr_i-list) (
      mapAttrsToList (
        i: attrs_j:
        mapAttrs (j: value: {
          name = i;
          inherit value;
        }) attrs_j
      ) attrs_j-attrs_i
    );

  lib.filesystem.dirEntryIsDirectory = baseName: type:
    (type == "symlink" && isNull (removeRegularFileSuffix baseName)) || type == "directory";

  lib.filesystem.removeDirRegularFiles =
    dir: path:
    filterAttrs dirEntryIsDirectory dir;

  lib.filesystem.tryImport = path: if pathExists path then import path else null;

  lib.lists.singleton = value: [ value ];

  lib.null.filterNullable = predicate: value: if isNull value then null else if predicate value then value else null;

  lib.null.isNotNull = value: value != null;

  lib.null.mapNullable = f: value: if isNull value then value else f value;

  lib.strings.removeRegularFileSuffix = baseName:
    mapNullable head (match ''(.*)\.(gitattributes|gitignore|md|nix)'' baseName);

  root = {
    inherit lib root;
    inputs = (import ./default.nix { }).inputs;
    outputs = {
      modules = (import ./modules/.by-name.nix).outputs;
      overlays = (import ./overlays/.by-name.nix).outputs;
      packages = (import ./packages/.by-name.nix).outputs;
    };
    path = ./.;
    srcPath = ../.;
  };
in
root
