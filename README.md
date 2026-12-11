# uwe5622-ng kernel module for NixOS

## Usage

```nix
# in your flake
inputs.uwe5622-nixos.url = "github:misuzu/uwe5622-nixos";

# in your NixOS configuration
imports = [
  inputs.uwe5622-nixos.nixosModules.uwe5622
  inputs.uwe5622-nixos.nixosModules.orangepi-zero3-dts-overlay
];
```

## Does this actually work?

Yes! Only on OrangePi Zero3 for now though. Tested on nixos-unstable with
kernels 6.18 (LTS) and 7.3. The package is marked broken on other kernels:
older ones don't build, and 7.4+ is untested.

On top of upstream uwe5622-ng, `package.nix` applies:

- `disable_powersave` module option (from armbian/uwe5622).
- `linux-7.3-compat.patch`: kernel 7.3 support (cfg80211 cookies passed by
  value; firmware files opened via init's root from kthreads, ported from
  armbian/uwe5622).
- `armbian-connect-roam-state.patch`: port of the armbian/uwe5622 connect/roam
  state fixes, so the driver no longer gets stuck in CONNECTING after a roam.

## Related projects

- [`uwe5622`](https://github.com/armbian/uwe5622): AW859A / UWE5622 Linux driver.
- [`uwe5622-ng`](https://github.com/LinuxMint-User/uwe5622-ng): AW859A / UWE5622 Linux driver (used here).
- [`orangepi-zero-3-dtb-neo`](https://github.com/LinuxMint-User/orangepi-zero-3-dtb-neo): Board device tree for Orange Pi Zero 3 (Allwinner H618): additive patch on top of the mainline DTS, plus a frozen self-contained DTS.
