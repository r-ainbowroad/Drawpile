let
  by-name = (import ../../.by-name.nix).root.outputs;
  inputs = (import ../../.by-name.nix).root.inputs;
in

{
  stdenv,
  lib,
  fetchFromGitHub,
  cargo,
  extra-cmake-modules,
  ninja ? null,
  rustc,
  rustPlatform,

  # common deps
  libzip,
  qt6Packages,

  # client deps
  ffmpeg,
  libsecret,
  libwebp,

  # optional client deps
  giflib,
  libvpx,
  miniupnpc,

  # optional server deps
  libmicrohttpd,
  libsodium,
  withSystemd ? lib.meta.availableOn stdenv.hostPlatform systemd,
  systemd ? null,

  # options
  buildClient ? true,
  buildClientGui ? true,
  buildClientHeadless ? false,
  buildServer ? true,
  buildServerGui ? true, # if false builds a headless server
  buildExtraTools ? false,

  ...
}:

let
  gitignoreSourceWith =
    let
      inherit (inputs.gitignore.lib) gitignoreFilterWith;
      inherit (lib.sources) cleanSourceWith;
    in
    args@{ path, ... }:
    cleanSourceWith {
      name = "source";
      filter = gitignoreFilterWith (removeAttrs args [ "path" ] // { basePath = path.origSrc or path; });
      src = path;
    };
in

assert lib.assertMsg (
  buildClient || buildServer || buildExtraTools
) "You must specify at least one of buildClient, buildServer, or buildExtraTools.";
assert lib.assertMsg (buildClient -> (
  buildClientGui || buildClientHeadless
)) "You, when specifying buildClient, must specify at least one of buildClientGui or buildClientHeadless.";

let
  clientDeps = [
    qt6Packages.qtbase
  ];

  clientGuiDeps = [
    qt6Packages.qtkeychain
    qt6Packages.qtmultimedia
    qt6Packages.qtsvg
    qt6Packages.qttools
    ffmpeg
    libsecret
    libwebp
    # optional:
    giflib # gif animation export support
    libvpx # WebM video export
    miniupnpc # automatic port forwarding
  ];

  clientHeadlessDeps = [
    qt6Packages.qtmqtt
    qt6Packages.qcoro
  ];

  serverDeps = [
    # optional:
    libmicrohttpd # HTTP admin api
    libsodium # ext-auth support
  ]
  ++ lib.optional withSystemd systemd;

in
stdenv.mkDerivation rec {
  pname = "drawpile";
  version = "2.2.2";

  src = gitignoreSourceWith {
    path = (import ../../.by-name.nix).root.srcPath;
    extraRules = ''
      /*.nix
      /nix
    '';
  };

  cargoDeps = rustPlatform.importCargoLock {
    lockFile = src + "/Cargo.lock";
  };

  nativeBuildInputs = [
    cargo
    extra-cmake-modules
    ninja
    rustc
    rustPlatform.cargoSetupHook
    (
      if (buildClient && buildClientGui) || buildServerGui then
        qt6Packages.wrapQtAppsHook
      else
        qt6Packages.wrapQtAppsNoGuiHook
    )
  ];

  buildInputs = [
    libzip
    qt6Packages.qtwebsockets
  ]
  ++ lib.optionals buildClient clientDeps
  ++ lib.optionals buildClientGui clientGuiDeps
  ++ lib.optionals buildClientHeadless clientHeadlessDeps
  ++ lib.optionals buildServer serverDeps;

  cmakeFlags = [
    (lib.cmakeFeature "INITSYS" (lib.optionalString withSystemd "systemd"))
    (lib.cmakeBool "CLIENT" buildClient)
    (lib.cmakeBool "CLIENT_GUI" buildClientGui)
    (lib.cmakeBool "CLIENT_HEADLESS" buildClientHeadless)
    (lib.cmakeBool "SERVER" buildServer)
    (lib.cmakeBool "SERVERGUI" buildServerGui)
    (lib.cmakeBool "TOOLS" buildExtraTools)
  ];

  meta = {
    description = "Collaborative drawing program that allows multiple users to sketch on the same canvas simultaneously";
    homepage = "https://drawpile.net/";
    downloadPage = "https://drawpile.net/download/";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ fgaz ];
    platforms = lib.platforms.unix;
    broken = stdenv.hostPlatform.isDarwin;
  }
  // lib.optionalAttrs buildServer {
    mainProgram = "drawpile-srv";
  }
  // lib.optionalAttrs buildClient {
    mainProgram = "drawpile";
  };
}
