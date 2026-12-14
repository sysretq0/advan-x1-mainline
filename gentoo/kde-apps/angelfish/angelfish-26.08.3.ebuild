# Copyright 2026 sysretq0
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit ecm

DESCRIPTION="Web browser for Plasma Mobile"
HOMEPAGE="https://apps.kde.org/angelfish/"
SRC_URI="https://download.kde.org/stable/release-service/${PV}/src/${P}.tar.xz"

LICENSE="GPL-3+"
SLOT="6"
KEYWORDS="~arm64"

# Dependencies from upstream CMakeLists.txt, angelfish 26.08.3:
# Qt6 Core, Quick, Gui, Svg, QuickControls2, Sql, Widgets,
# WebEngineCore, WebEngineQuick; KF6 Kirigami, Purpose, I18n, Config,
# CoreAddons, DBusAddons, WindowSystem, Notifications, Crash;
# KF6KirigamiAddons, FutureSQL6, QCoro6 Core/Quick/Qml.
# Corrosion/adblocker optional, not enabled.
DEPEND="
	dev-db/futuresql
	dev-libs/kirigami-addons:6
	dev-libs/qcoro[dbus,qml]
	dev-qt/qtbase:6[gui,sql,widgets]
	dev-qt/qtdeclarative:6
	dev-qt/qtsvg:6
	dev-qt/qtwebengine:6[qml,widgets]
	kde-frameworks/kconfig:6
	kde-frameworks/kcoreaddons:6
	kde-frameworks/kcrash:6
	kde-frameworks/kdbusaddons:6
	kde-frameworks/ki18n:6
	kde-frameworks/kirigami:6
	kde-frameworks/knotifications:6
	kde-frameworks/kwindowsystem:6
	kde-frameworks/purpose:6
"
RDEPEND="
	${DEPEND}
	kde-frameworks/qqc2-desktop-style:6
"
BDEPEND="kde-frameworks/extra-cmake-modules"

src_configure() {
	local mycmakeargs=(
		-DBUILD_TESTING=OFF
	)
	ecm_src_configure
}
