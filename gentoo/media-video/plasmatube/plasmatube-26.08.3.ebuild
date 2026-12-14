# Copyright 2026 sysretq0
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit ecm

DESCRIPTION="YouTube client for Plasma Mobile"
HOMEPAGE="https://apps.kde.org/plasmatube/"
SRC_URI="https://download.kde.org/stable/release-service/${PV}/src/${P}.tar.xz"

LICENSE="GPL-3+"
SLOT="6"
KEYWORDS="~arm64"

# Dependencies from upstream CMakeLists.txt, plasmatube 26.08.3:
# Qt6 Core, Quick, Gui, Svg, QuickControls2, Widgets, Concurrent, DBus;
# KF6 CoreAddons, Config, Kirigami, I18n, DBusAddons, WindowSystem;
# KF6KirigamiAddons, MpvQt, Qt6Keychain, org.kde.purpose QML module.
DEPEND="
	dev-libs/kirigami-addons:6
	dev-libs/qtkeychain
	dev-qt/qtbase:6[concurrent,dbus,gui,widgets]
	dev-qt/qtdeclarative:6
	dev-qt/qtsvg:6
	kde-frameworks/kconfig:6
	kde-frameworks/kcoreaddons:6
	kde-frameworks/kdbusaddons:6
	kde-frameworks/ki18n:6
	kde-frameworks/kirigami:6
	kde-frameworks/kwindowsystem:6
	kde-frameworks/purpose:6
	media-libs/mpvqt:6
"
RDEPEND="
	${DEPEND}
	net-misc/yt-dlp
"
BDEPEND="kde-frameworks/extra-cmake-modules"

src_configure() {
	local mycmakeargs=(
		-DBUILD_TESTING=OFF
	)
	ecm_src_configure
}
