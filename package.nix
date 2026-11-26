{
  lib,
  stdenv,
  testers,

  autoreconfHook,
  dbus,
  gawk,
  iproute2,
  jq,
  kmod,
  libgcrypt,
  libgpg-error,
  libnl,
  logger,
  makeWrapper,
  pandoc,
  pkg-config,
  systemd,
  validatePkgConfig,

  enablePandoc ? false,
  withCompat ? "suse",
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "wicked";
  version = lib.fileContents ./VERSION;
  __structuredAttrs = true;
  strictDeps = true;

  src = ./.;

  # For an explanation of what goes where see the following link:
  # https://nixos.org/manual/nixpkgs/stable/#variables-specifying-dependencies
  nativeBuildInputs = [
    autoreconfHook
    gawk
    jq
    libgcrypt.dev
    libgpg-error.dev
    makeWrapper
    pkg-config
    validatePkgConfig
  ]
  ++ lib.optional enablePandoc pandoc;

  buildInputs = [
    dbus
    iproute2
    kmod
    libgcrypt
    libnl
    systemd
  ];

  configurePlatforms = [
    "build"
    "host"
  ];

  configureFlags = [
    (lib.enableFeature enablePandoc "pandoc")
    (lib.withFeatureAs (toString withCompat != "") "compat" withCompat)
  ];

  env.NIX_CFLAGS_COMPILE = toString [
    "-DNI_MODPROBE_BIN=\"${lib.getExe' kmod "modprobe"}\""
  ];

  passthru.tests.pkg-config = testers.hasPkgConfigModules {
    package = finalAttrs.finalPackage;
    versionCheck = true;
  };

  meta = {
    description = "Network configuration infrastructure";
    longDescription = ''
      Wicked is a network configuration infrastructure incorporating a number of existing
      frameworks into a unified architecture, providing a DBUS interface to network
      configuration.
    '';
    homepage = "https://github.com/openSUSE/wicked";
    license = lib.licenses.gpl2Plus;
    mainProgram = "wicked";
    platforms = lib.platforms.all;
    pkgConfigModules = [ "wicked" ];
  };
})
