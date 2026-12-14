# Copyright 2026 sysretq0
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit git-r3 systemd toolchain-funcs udev

DESCRIPTION="Advan X1 (MediaTek MT6789) userspace services: CCCI modem, connsys, IMS, audio"
HOMEPAGE="https://github.com/sysretq0/advan-x1-mainline"
EGIT_REPO_URI="https://github.com/sysretq0/advan-x1-mainline.git"

# The ModemManager plugin compiles against ModemManager's internal
# headers, so it must be built from the same version that is installed.
# Gentoo stable arm64 is 1.24.2; bump MM_VER and the =net-misc/modemmanager
# dependency together, and regenerate the Manifest.
MM_VER="1.24.2"
SRC_URI="modemmanager? (
	https://gitlab.freedesktop.org/mobile-broadband/ModemManager/-/archive/${MM_VER}/ModemManager-${MM_VER}.tar.bz2
)"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~arm64"
IUSE="+audio +connsys +ims +modemmanager"

# CFLAGS come from make.conf. -O2 is the tested level; -O3 also compiles
# clean, but these daemons are I/O bound and gain nothing from it.
DEPEND="
	dev-libs/glib:2
	audio? ( sys-kernel/linux-headers )
	modemmanager? (
		=net-misc/modemmanager-${MM_VER}*[mbim,policykit,qmi,qrtr,systemd,udev]
		dev-libs/libgudev
		net-libs/libmbim
		net-libs/libqmi
		net-libs/libqrtr-glib
	)
"
RDEPEND="
	${DEPEND}
	dev-lang/python
	media-libs/alsa-ucm-conf
	net-misc/networkmanager[modemmanager]
	sys-apps/systemd
	audio? (
		media-sound/alsa-utils
		media-video/pipewire[pipewire-alsa,sound-server]
		media-video/wireplumber
	)
	modemmanager? ( net-misc/modemmanager[mbim,policykit,qmi,qrtr,systemd,udev] )
"
BDEPEND="
	dev-util/glib-utils
	virtual/pkgconfig
"

src_unpack() {
	git-r3_src_unpack
	if use modemmanager; then
		unpack "ModemManager-${MM_VER}.tar.bz2"
		mv "${WORKDIR}/ModemManager-${MM_VER}" "${WORKDIR}/mm-src" || die
	fi
}

src_compile() {
	local cc=$(tc-getCC)
	local common=(${CFLAGS} ${CPPFLAGS} -Wall -Wextra -std=c11 ${LDFLAGS})

	# Standalone CCCI daemons: no library dependencies beyond libc.
	"${cc}" "${common[@]}" tools/ccci_fsd/ccci_fsd.c -o ccci_fsd || die
	"${cc}" "${common[@]}" tools/ccci_rpcd/ccci_rpcd.c -o ccci_rpcd || die

	if use connsys; then
		"${cc}" "${common[@]}" tools/mtk_connsys/mtk-wmt-init.c \
			-o mtk-wmt-init || die
	fi

	if use ims; then
		"${cc}" "${common[@]}" -pthread tools/mtk_imsd/mtk_volte_rtp.c \
			-o mtk_volte_rtp -ldl -lpthread || die
	fi

	if use audio; then
		"${cc}" "${common[@]}" \
			$($(tc-getPKG_CONFIG) --cflags glib-2.0 gio-2.0 gio-unix-2.0 gobject-2.0 gmodule-2.0) \
			tools/ccci_audd/ccci_audd.c -o ccci_audd \
			-Wl,--as-needed \
			$($(tc-getPKG_CONFIG) --libs glib-2.0 gio-2.0 gobject-2.0 gmodule-2.0) \
			|| die
	fi

	if use modemmanager; then
		local mm="${WORKDIR}/mm-src"
		mkdir -p "${WORKDIR}/mm-gen" || die
		cat > "${WORKDIR}/mm-gen/config.h" <<-EOF || die
			#pragma once
			#define WITH_UDEV 1
			#define WITH_POLKIT 1
			#define WITH_SUSPEND_RESUME 1
			#define WITH_SYSTEMD_JOURNAL 1
			#define WITH_QMI 1
			#define WITH_MBIM 1
			#define WITH_QRTR 1
		EOF
		glib-mkenums \
			--template "${mm}/build-aux/templates/mm-enums-types.h.template" \
			"${mm}/src/mm-port.h" \
			"${mm}/src/mm-port-serial-at.h" \
			"${mm}/src/mm-base-bearer.h" \
			"${mm}/src/mm-iface-modem-3gpp.h" \
			"${mm}/src/mm-iface-modem-messaging.h" \
			> "${WORKDIR}/mm-gen/mm-daemon-enums-types.h" || die

		"${cc}" ${CFLAGS} ${CPPFLAGS} -Wall -Wextra \
			-Wno-unused-parameter -Wno-missing-field-initializers \
			-fPIC -shared -fvisibility=hidden \
			-DMM_MODULE_NAME='"mtk-ccci"' \
			-I"${WORKDIR}/mm-gen" \
			-Itools/modemmanager-mtk-ccci \
			-I"${ESYSROOT}/usr/include/ModemManager" \
			-I"${ESYSROOT}/usr/include/libmm-glib" \
			-I"${ESYSROOT}/usr/include/libqmi-glib" \
			-I"${ESYSROOT}/usr/include/libmbim-glib" \
			-I"${ESYSROOT}/usr/include/libqrtr-glib" \
			-I"${mm}/src" -I"${mm}/src/plugins" \
			-I"${mm}/src/kerneldevice" \
			-I"${mm}/libmm-glib" -I"${mm}/libmm-glib/generated" \
			-I"${mm}" \
			$($(tc-getPKG_CONFIG) --cflags glib-2.0 gio-2.0 gio-unix-2.0 gobject-2.0 gmodule-2.0 gudev-1.0) \
			tools/modemmanager-mtk-ccci/mm-plugin-mtk-ccci.c \
			tools/modemmanager-mtk-ccci/mm-modem-helpers-mtk-ccci.c \
			tools/modemmanager-mtk-ccci/mm-ims-bridge-mtk-ccci.c \
			-o libmm-plugin-mtk-ccci.so \
			${LDFLAGS} -Wl,--as-needed \
			$($(tc-getPKG_CONFIG) --libs glib-2.0 gio-2.0 gobject-2.0 gmodule-2.0) \
			-lmm-glib || die
	fi
}

# Units and scripts in the repo hardcode Debian /usr/local paths.
# Rewrite them to Gentoo paths at install time; do not edit the sources.
fix_paths() {
	sed -i \
		-e 's|/usr/local/sbin/|/usr/sbin/|g' \
		-e 's|/usr/local/lib/mtk-imsd/|/usr/lib/advan-x1/|g' \
		"$@" || die
}

src_install() {
	# Binaries: /usr/sbin, not /usr/local/sbin.
	dosbin ccci_fsd ccci_rpcd
	use connsys && dosbin mtk-wmt-init
	use ims && dosbin mtk_volte_rtp
	use audio && dosbin ccci_audd

	exeinto /usr/sbin
	doexe tools/ccci_fsd/ccci-fsd-launch.sh
	doexe tools/mtk-wwan-connect/mtk-wwan-connect.py
	mv "${ED}/usr/sbin/mtk-wwan-connect.py" "${ED}/usr/sbin/mtk-wwan-connect" || die
	doexe rootfs/advan-x1-support/usr/local/sbin/advan-x1-usb-gadget.sh
	fix_paths "${ED}/usr/sbin/ccci-fsd-launch.sh"

	if use ims; then
		exeinto /usr/lib/advan-x1
		doexe tools/mtk_imsd/mtk-imsd.py
		insinto /usr/lib/advan-x1
		doins tools/mtk_imsd/smspdu.py
		fix_paths "${ED}/usr/lib/advan-x1/mtk-imsd.py"
	fi

	# systemd units, with paths fixed.
	local unit
	for unit in \
		tools/ccci_fsd/ccci-fsd.service \
		tools/mtk-wwan-connect/mtk-wwan-connect.service \
		rootfs/advan-x1-support/etc/systemd/system/advan-x1-usb-gadget.service \
		$(usev audio tools/ccci_audd/ccci-audd.service) \
		$(usev connsys tools/mtk_connsys/mtk-connsys.service) \
		$(usev ims tools/mtk_imsd/mtk-imsd.service)
	do
		cp "${unit}" "${T}/" || die
		fix_paths "${T}/$(basename "${unit}")"
		systemd_dounit "${T}/$(basename "${unit}")"
	done

	# ModemManager plugin + drop-in + udev rule.
	if use modemmanager; then
		local plugindir=$($(tc-getPKG_CONFIG) --variable=plugindir ModemManager)
		[[ -n ${plugindir} ]] || plugindir="/usr/$(get_libdir)/ModemManager"
		exeinto "${plugindir#${EPREFIX}}"
		doexe libmm-plugin-mtk-ccci.so
		insinto /etc/systemd/system/ModemManager.service.d
		newins tools/modemmanager-mtk-ccci/ModemManager-mtk-ccci.conf 10-mtk-ccci.conf
		udev_dorules tools/modemmanager-mtk-ccci/77-mm-mtk-ccci.rules
	fi

	udev_dorules rootfs/advan-x1-support/etc/udev/rules.d/70-advan-x1-hw.rules

	# Rootfs configs that are distro-neutral. GNOME gschema override and
	# cloud-init config are intentionally not installed: Plasma desktop.
	insinto /etc/NetworkManager/conf.d
	doins rootfs/advan-x1-support/etc/NetworkManager/conf.d/*.conf
	insinto /etc/systemd/journald.conf.d
	doins rootfs/advan-x1-support/etc/systemd/journald.conf.d/*.conf
	insinto /etc/systemd/logind.conf.d
	doins rootfs/advan-x1-support/etc/systemd/logind.conf.d/*.conf
	insinto /etc/systemd/network
	doins rootfs/advan-x1-support/etc/systemd/network/*.network
	insinto /etc/systemd/system/systemd-networkd-wait-online.service.d
	doins rootfs/advan-x1-support/etc/systemd/system/systemd-networkd-wait-online.service.d/*.conf
	insinto /etc/systemd
	doins rootfs/advan-x1-support/etc/systemd/zram-generator.conf

	# ALSA UCM2 + PipeWire/WirePlumber.
	insinto /usr/share/alsa/ucm2/MediaTek/mt6789-mt6366
	doins tools/ucm2/MediaTek/mt6789-mt6366/*.conf
	dosym ../../MediaTek/mt6789-mt6366/mt6789-mt6366.conf \
		/usr/share/alsa/ucm2/conf.d/mt6789-mt6366/mt6789-mt6366.conf
	if use audio; then
		insinto /etc/pipewire/pipewire-pulse.conf.d
		doins tools/pipewire/pipewire-pulse/50-mt6789-latency.conf
		insinto /etc/wireplumber/wireplumber.conf.d
		doins tools/pipewire/wireplumber/50-mt6789-alsa.conf
	fi
}

pkg_postinst() {
	udev_reload
	elog "Enable the services:"
	elog "  systemctl enable ccci-fsd ccci-audd mtk-connsys advan-x1-usb-gadget"
	elog "  systemctl enable ModemManager mtk-imsd systemd-networkd"
	elog "mtk-wwan-connect is the fallback when ModemManager is absent;"
	elog "do not enable it together with ModemManager."
	elog "Check the modem with: mmcli -L"
}
