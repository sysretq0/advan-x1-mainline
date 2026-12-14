# Advan X1 userspace on Gentoo

Gentoo overlay for the Advan X1 (MT6789) userspace services.
Replaces the Debian `advan-x1-support.deb` build
(`scripts/build-userspace-tools.sh`) on a Gentoo rootfs.
Kernel, FIT, initramfs and DTB are unchanged.

Target setup: arm64, systemd, Plasma desktop now,
Plasma Mobile shell compiled later after first boot.
No GNOME: the gschema override and GNOME Mobile build are not used.

## What gets installed

- `ccci_fsd`, `ccci_rpcd` — CCCI modem filesystem / RPC daemons
- `ccci_audd` — voice speech audio bridge (USE=audio)
- `mtk-wmt-init` + `mtk-connsys.service` — Wi-Fi/Bluetooth init (USE=connsys)
- `mtk-imsd`, `mtk_volte_rtp` — VoLTE/IMS (USE=ims)
- `libmm-plugin-mtk-ccci.so` — ModemManager plugin (USE=modemmanager)
- `mtk-wwan-connect` — standalone fallback, do not enable with ModemManager
- systemd units, udev rules, NetworkManager/systemd-networkd configs,
  ALSA UCM2, PipeWire/WirePlumber configs, USB gadget service

Binaries go to `/usr/sbin`, not Debian's `/usr/local/sbin`.
The ebuild rewrites the hardcoded paths in units/scripts at install time.
Sources in `tools/` are not modified.

## Install

1. Stage3 arm64 systemd into a spare rootfs. Keep the Debian rootfs
   bootable as fallback. Do not convert in place.

2. Select the Plasma/systemd profile. Use the exact name your stage3 shows:

   ```
   eselect profile list
   eselect profile set default/linux/arm64/23.0/desktop/plasma/systemd
   ```

3. Merge `etc/portage/make.conf.advan-x1` into `/etc/portage/make.conf`
   and copy `etc/portage/package.use/advan-x1` to
   `/etc/portage/package.use/advan-x1`.

   CFLAGS are `-O2 -mcpu=cortex-a76.cortex-a55`. `-O3` compiles these
   daemons clean, but they are I/O bound; do not set global `-O3`.

4. Add this overlay. Point Portage at this directory, for example
   `/etc/portage/repos.conf/advan-x1.conf`:

   ```
   [advan-x1]
   location = /var/db/repos/advan-x1
   sync-type = git
   sync-uri = https://github.com/sysretq0/advan-x1-mainline.git
   auto-sync = yes
   ```

   Note: the overlay root is the `gentoo/` directory in that repo, so
   either clone and set `location` to the `gentoo/` subdirectory, or
   copy `gentoo/` to `/var/db/repos/advan-x1`.

5. Install Plasma and the services. Use binary packages for Qt/Plasma:

   ```
   emerge --ask --getbinpkg kde-plasma/plasma-meta
   emerge --ask sys-apps/advan-x1-support
   ```

6. Enable services:

   ```
   systemctl enable ccci-fsd ccci-audd mtk-connsys advan-x1-usb-gadget
   systemctl enable ModemManager mtk-imsd systemd-networkd
   systemctl enable sddm
   ```

7. Verify, in this order:

   ```
   systemctl status ccci-fsd mtk-connsys ModemManager
   mmcli -L
   ip link
   wpctl status
   ```

## ModemManager version pin

The plugin compiles against ModemManager internal headers.
It must match the installed ModemManager exactly.
The ebuild pins `=net-misc/modemmanager-1.24.2*`, Gentoo stable arm64,
and downloads the matching 1.24.2 source for its headers.
To move to a newer ModemManager: bump `MM_VER` and the dependency in
the ebuild together, then regenerate the Manifest
(`pkgdev manifest` or `ebuild ... manifest`).

If `mmcli -L` shows no modem, check first that the plugin landed in
ModemManager's real plugin directory
(`pkg-config --variable=plugindir ModemManager`, Gentoo `/usr/lib64/...`,
not Debian `/usr/lib/aarch64-linux-gnu/...`) and that ModemManager was
built with `systemd udev qmi mbim qrtr`.

## Plasma Mobile shell, later

Boot Plasma desktop first and get modem/audio/connsys verified.
Then compile the Plasma Mobile shell components in this overlay as
separate ebuilds on top of the in-tree KWin/Plasma stack.
Do not block the Gentoo boot on the mobile shell.
