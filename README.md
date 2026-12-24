# Fresco Logic FL2000 Linux DRM/KMS driver

This repository contains an out-of-tree DRM/KMS driver for Fresco Logic FL2000
USB display adapters (USB ID `1d5c:2000`). It registers a DRM device so a Linux
desktop can discover the adapter as a display output.

The modern driver and Arch DKMS package are in [drm/](drm/README.md). They are
based on the GPL-2.0 `Samuv5/fl2000_drm` implementation, which in turn credits
the Fresco Logic reference driver and the earlier `klogg/fl2000_drm` work.
Fresco Logic's original Linux 3.10-era driver and sample program remain in
[`src/`](src/) and [`sample/`](sample/); that legacy driver uses a vendor
userspace API and is not a DRM/KMS driver. Do not load both drivers for the
same adapter.

## Arch Linux / Manjaro

Install DKMS, build tools, and headers for the kernel you boot:

```sh
sudo pacman -S --needed base-devel dkms linux-headers
```

For another kernel flavor, install its matching headers instead (for example
`linux-lts-headers` on Arch LTS or the corresponding `linuxXX-headers` package
on Manjaro). Then build and install the DKMS package:

```sh
cd drm
makepkg -si
```

The adapter exposes a virtual CD-ROM as well as its display interfaces. Ignore
that storage interface to prevent its timeout from resetting the USB device:

```sh
echo 'options usb-storage quirks=1d5c:2000:i' |
  sudo tee /etc/modprobe.d/fl2000-storage.conf
sudo mkinitcpio -P
```

Reconnect the adapter (or reboot with it connected). If the module did not load
automatically, run `sudo modprobe fl2000`. Verify detection with:

```sh
dmesg | grep -i fl2000
ls /sys/class/drm/
```

The monitor should then appear in the desktop's display settings. DKMS rebuilds
the module for installed kernels when their matching headers are available.

## Manual build

From the repository root, build against the running kernel's headers:

```sh
make
sudo insmod drm/fl2000.ko
```

To select another installed kernel build tree, set `KSRC`, for example:

```sh
make KSRC=/path/to/linux-headers
```

## Scope and validation

The DRM implementation provides modesetting, framebuffer streaming over USB,
monitor detection, and the optional IT66121 HDMI transmitter path. USB 3.x is
strongly recommended; available modes are constrained by USB bandwidth and
the display chipset. HDMI audio is not implemented. See
[`drm/README.md`](drm/README.md) for additional limitations and the conversion
test.

The DRM source is documented upstream as building on Linux 6.18 LTS and newer.
This checkout was prepared on Windows without Linux kernel headers or a Linux
build toolchain, so the module has not been compiled or hardware-tested here.
In particular, verify HDMI output on the specific adapter after installing.
