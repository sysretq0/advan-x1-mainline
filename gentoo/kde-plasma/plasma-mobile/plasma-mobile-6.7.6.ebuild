# Copyright 2026 sysretq0
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit ecm

DESCRIPTION="Plasma Mobile shell components for phones"
HOMEPAGE="https://plasma-mobile.org/"
SRC_URI="https://download.kde.org/stable/plasma/${PV}/${P}.tar.xz"

LICENSE="GPL-2+"
SLOT="6"
KEYWORDS="~arm64"
IUSE="systemd"

# Version must match installed Plasma. This ebuild is for Plasma 6.7.6,
# the version in Gentoo kde-plasma at time of writing. If plasma-meta
# is a different version, rename this ebuild to that version first.
DEPEND="
	dev-libs/kirigami-addons
	dev-libs/qcoro[dbus,qml]
	dev-libs/wayland
	kde-frameworks/kauth:6
	kde-frameworks/kcmutils:6
	kde-frameworks/kconfig:6
	kde-frameworks/kcoreaddons:6
	kde-frameworks/kdbusaddons:6
	kde-frameworks/kglobalaccel:6
	kde-frameworks/ki18n:6
	kde-frameworks/kio:6
	kde-frameworks/kirigami:6
	kde-frameworks/kitemmodels:6
	kde-frameworks/kjobwidgets:6
	kde-frameworks/knotifications:6
	kde-frameworks/kpackage:6
	kde-frameworks/kservice:6
	kde-frameworks/kwindowsystem:6
	kde-frameworks/modemmanager-qt:6
	kde-frameworks/networkmanager-qt:6
	kde-plasma/kpipewire:6
	kde-plasma/kwayland:6
	kde-plasma/kwin:6
	kde-plasma/layer-shell-qt:6
	kde-plasma/libkscreen:6
	kde-plasma/libplasma:6
	kde-plasma/milou:6
	kde-plasma/plasma-activities:6
	kde-plasma/plasma-nano:6
	kde-plasma/plasma-nm:6
	kde-plasma/plasma-pa:6
	dev-libs/plasma-wayland-protocols
	kde-plasma/plasma-workspace:6
	media-libs/libepoxy
	dev-util/vulkan-headers
	media-libs/vulkan-loader
	virtual/libudev
	x11-libs/libxcb
"
RDEPEND="${DEPEND}"
BDEPEND="kde-frameworks/extra-cmake-modules"

src_prepare() {
	# Upstream CMakeLists includes ECMFindQmlModule twice but not
	# ECMQmlModule, so ecm_add_qml_module is unknown in
	# components/waydroidintegrationplugin. Add the missing include.
	sed -i 's/^include(ECMFindQmlModule)$/include(ECMFindQmlModule)\ninclude(ECMQmlModule)/' CMakeLists.txt || die
	ecm_src_prepare
}

src_configure() {
	local mycmakeargs=(
		-DINSTALL_SYSTEMD_SERVICE=$(usex systemd)
		-DBUILD_TESTING=OFF
	)
	ecm_src_configure
}
