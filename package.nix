{
  lib,
  stdenv,
  fetchFromGitHub,
  kernel,
  kernelModuleMakeFlags,
  firmwarePath ? "/run/current-system/firmware",
}:

let
  kdir = "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build";
in
stdenv.mkDerivation {
  pname = "uwe5622";
  version = "0-unstable-2026-12-10-${kernel.modDirVersion}";

  src = fetchFromGitHub {
    owner = "armbian";
    repo = "uwe5622";
    rev = "42f2b31c8e10364213c3b284f87e8ae0fe70dd39";
    hash = "sha256-ZjDZB7UtNv16TTTMGUS+iiOegmhdzPB4lupoJLZYhAU=";
  };

  nativeBuildInputs = kernel.moduleBuildDependencies;
  hardeningDisable = [
    "pic"
    "format"
  ];

  # wcnmodem.bin and the WiFi/RF .ini files are read with filp_open(), so
  # they need absolute paths into the NixOS firmware directory.  The BT .ini
  # files go through request_firmware() and need no changes.
  postPatch = ''
    substituteInPlace unisocwifi/rf_marlin3.c \
      --replace-fail '"/lib/firmware"' '"${firmwarePath}"'
    substituteInPlace unisocwcn/platform/rf/rf.c \
      --replace-fail '"/lib/firmware/' '"${firmwarePath}/'
    substituteInPlace unisocwcn/platform/wcn_boot.c \
      --replace-fail '"/lib/firmware/"' '"${firmwarePath}/"'
  '';

  # Same configuration as the upstream dkms.conf (Allwinner variant).
  makeFlags = kernelModuleMakeFlags ++ [
    "-C"
    kdir
    "CONFIG_AW_WIFI_DEVICE_UWE5622=y"
    "CONFIG_WLAN_UWE5622=m"
    "CONFIG_TTY_OVERY_SDIO=m"
    "UNISOC_FW_PATH_CONFIG=\"${firmwarePath}/\""
  ];

  preBuild = ''
    makeFlagsArray+=(M="$PWD")
  '';

  buildFlags = [ "modules" ];

  installFlags = [
    "INSTALL_MOD_PATH=${placeholder "out"}"
    "INSTALL_MOD_DIR=extra/uwe5622"
  ];
  installTargets = [ "modules_install" ];

  postInstall = ''
    rm -f $out/lib/modules/*/modules.*
  '';

  meta = {
    description = "Unisoc UWE5622 WiFi and Bluetooth driver (Armbian, out-of-tree)";
    homepage = "https://github.com/armbian/uwe5622";
    license = lib.licenses.gpl2Only;
    platforms = [ "aarch64-linux" ];
    # Builds on 6.12 through 7.3; fails on 6.6 and older, and 7.4+ is
    # untested.
    broken = kernel.kernelOlder "6.12" || kernel.kernelAtLeast "7.4";
  };
}
