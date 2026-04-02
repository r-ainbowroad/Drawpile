{
  drawpile-full,
  lib,
  mkShell,
  ...
}:
let
  inherit (lib.attrsets) getBin getDev getLib;
  inherit (lib.strings) escapeShellArg;

  getSplice = spliceName: pkg: pkg.__spliced.${spliceName} or pkg;

  mkShell' = lib.customisation.extendMkDerivation {
    constructDrv = mkShell;
    extendDrvArgs =
      finalAttrs: attrs:
      let
        mergeInputs =
          nativeName: name:
          attrs.${nativeName} or [ ]
          ++ lib.lists.subtractLists attrs.inputsFrom (
            lib.lists.flatten (lib.attrsets.catAttrs name attrs.inputsFrom)
          );
      in
      {
        nativeBuildInputs = mergeInputs "nativeBuildInputs" "buildInputs";
        propagatedNativeBuildInputs = mergeInputs "propagatedNativeBuildInputs" "propagatedBuildInputs";
      };
  };
in
mkShell' (finalAttrs: {
  name = "drawpile-shell";

  __structuredAttrs = true;
  strictDeps = true;

  inputsFrom = [ drawpile-full ];

  depsBuildBuild = [
  ];
  nativeBuildInputs = [
  ];
  buildInputs = [
  ];
})
