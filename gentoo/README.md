# Advan X1 userspace on Gentoo

Gentoo overlay for the Advan X1 (MT6789) userspace services.
Replaces the Debian `advan-x1-support.deb` build
(`scripts/build-userspace-tools.sh`) on a Gentoo rootfs.
Kernel, FIT, initramfs and DTB are unchanged.

Target setup: arm64, systemd, Plasma Mobile shell on the
Plasma/KWin stack, with plasma-keyboard as the soft keyboard.
Plasma desktop session remains available as fallback.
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

   `VIDEO_CARDS="panfrost"` is required. A prebuilt Mesa without
   Panfrost falls back to llvmpipe on the Mali-G57. Mesa therefore
   compiles from source once, with its mesa_clc build dependency;
   Qt/Plasma stay binary. Do not add libdrm for this: Mesa's
   Panfrost dependency does not select a libdrm VIDEO_CARDS flag,
   and kmsro is not a separate Gentoo VIDEO_CARDS value. After
   installing, verify both DRI entry points exist:
   `/usr/lib64/dri/panfrost_dri.so` for rendering and
   `/usr/lib64/dri/mediatek_dri.so` for the display controller.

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

5. Install Plasma, Plasma Mobile, keyboard and the services.
   Use binary packages for Qt/Plasma where available; plasma-mobile
   and plasma-keyboard compile from source. Plasma Mobile version
   must match installed Plasma, currently 6.7.6:

   ```
   emerge --ask --getbinpkg kde-plasma/plasma-meta
   emerge --ask kde-plasma/plasma-mobile kde-plasma/plasma-keyboard
   emerge --ask kde-apps/qmlkonsole
   emerge --ask sys-apps/advan-x1-support
   emerge --ask --changed-use media-libs/mesa
   ```

   In a chroot, bind-mount proc, sys and dev before emerging, and
   disable Portage sandbox features that need namespaces the chroot
   host may not provide:

   ```
   mount -t proc proc /mnt/gentoo/proc
   mount --rbind /sys /mnt/gentoo/sys
   mount --make-rslave /mnt/gentoo/sys
   mount --rbind /dev /mnt/gentoo/dev
   mount --make-rslave /mnt/gentoo/dev
   mount -t tmpfs -o size=256M tmpfs /mnt/gentoo/dev/shm
   chroot /mnt/gentoo /bin/bash
   FEATURES="-ipc-sandbox -network-sandbox -pid-sandbox -sandbox -usersandbox -userpriv" \
     emerge --ask kde-plasma/plasma-mobile
   ```

   Configure SDDM for a Wayland greeter. The X11 greeter fails on
   the split mediatek-drm display / Mali render DRM devices.
   `/etc/sddm.conf.d/10-wayland.conf`:

   ```
   [General]
   DisplayServer=wayland
   GreeterEnvironment=QT_WAYLAND_SHELL_INTEGRATION=layer-shell

   [Wayland]
   CompositorCommand=kwin_wayland --drm --no-lockscreen --no-global-shortcuts --inputmethod plasma-keyboard --locale1
   ```

   User session and lockscreen keyboard, `~/.config/kwinrc`:

   ```
   [Wayland]
   InputMethod=/usr/share/applications/org.kde.plasma.keyboard.desktop
   VirtualKeyboardEnabled=true
   ```

   Select the Plasma Mobile session at the SDDM greeter.

6. Enable services:

   ```
   systemctl enable ccci-fsd ccci-audd mtk-connsys advan-x1-usb-gadget
   systemctl enable ModemManager mtk-imsd NetworkManager systemd-networkd
   systemctl enable sddm
   systemctl --global enable pipewire wireplumber pipewire-pulse
   ```

   PipeWire must be built with `pipewire-alsa`. The Gentoo arm64
   binhost build has it off, so Portage compiles PipeWire from
   source once; that is expected, do not force the binary with
   `--binpkg-respect-use=n`. Without the ALSA plugin config
   (`/etc/alsa/conf.d/99-pipewire-default-hook.conf`), ALSA-direct apps
   such as Angelfish/QtWebEngine (binhost build is `-pulseaudio`)
   bypass PipeWire and ignore the system volume control.
   `media-sound/alsa-utils` is required for `alsaucm` (ccci-audd
   UCM routing) and `amixer`.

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

## Plasma Mobile shell

`kde-plasma/plasma-mobile-6.7.6` in this overlay builds the Plasma
Mobile shell matching Plasma 6.7.6. It declares Vulkan headers/loader
required through KWin CMake config, and its `src_prepare` adds the
missing `include(ECMQmlModule)` upstream omits, without which
`ecm_add_qml_module` is unknown in waydroidintegrationplugin.

Verified by emerge in Gentoo chroot: plasma-mobile installed and
`plasma-mobile.desktop` present in `/usr/share/wayland-sessions/`.

Connsys Wi-Fi/Bluetooth firmware is not in this overlay. It lives in
`initramfs/lib/firmware/` in the main repo and is staged by init to
`/run/firmware` with `firmware_class.path` handoff.
