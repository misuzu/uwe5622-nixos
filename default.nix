{ config, pkgs, lib, ... }:
{
  boot.extraModulePackages = [ (config.boot.kernelPackages.callPackage ./package.nix { }) ];

  # https://github.com/orangepi-xunlong/linux-orangepi/issues/98
  boot.extraModprobeConfig = "options sprdwl_ng disable_powersave=1";

  boot.kernelModules = [
    "sprdwl_ng"
    "sprdbt_tty"
  ];

  hardware.firmware = [ (pkgs.callPackage ./firmware.nix { }) ];

  networking.networkmanager.wifi = {
    backend = "wpa_supplicant";
    scanRandMacAddress = false;
  };
}
