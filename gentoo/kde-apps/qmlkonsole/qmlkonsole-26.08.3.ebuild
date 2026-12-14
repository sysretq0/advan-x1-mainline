# Copyright 2026 sysretq0
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit ecm

DESCRIPTION="Terminal app for Plasma Mobile"
HOMEPAGE="https://apps.kde.org/qmlkonsole/"
SRC_URI="https://download.kde.org/stable/release-service/${PV}/src/${P}.tar.xz"

LICENSE="GPL-2+ LGPL-2+ CC0-1.0"
SLOT="6"
KEYWORDS="~arm64"

# Dependencies from upstream CMakeLists.txt, qmlkonsole 26.08.3:
# Qt6 Core, Quick, Test, Gui, Svg, QuickControls2, Widgets, Core5Compat;
# KF6 Kirigami, I18n, Config, CoreAddons, WindowSystem, Pty;
# KF6KirigamiAddons. KF6_MIN_VERSION 5.240.0, QT_MIN_VERSION 6.5.2.
DEPEND="
	dev-libs/kirigami-addons
	dev-qt/qt5compat:6
	dev-qt/qtbase:6[gui,widgets]
	dev-qt/qtdeclarative:6
	dev-qt/qtsvg:6
	kde-frameworks/kconfig:6
	kde-frameworks/kcoreaddons:6
	kde-frameworks/ki18n:6
	kde-frameworks/kirigami:6
	kde-frameworks/kpty:6
	kde-frameworks/kwindowsystem:6
"
RDEPEND="${DEPEND}"
BDEPEND="kde-frameworks/extra-cmake-modules"

src_configure() {
	local mycmakeargs=(
		-DBUILD_TESTING=OFF
	)
	ecm_src_configure
}
