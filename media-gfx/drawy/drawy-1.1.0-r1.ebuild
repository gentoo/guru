# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ECM_HANDBOOK="forceoptional"
KFMIN="6.19.0"
QTMIN="6.10.0"
KDE_ORG_COMMIT="9619187240c70538906be8c01c9c4a97fd882685" # it is tagged but no release
inherit kde.org ecm xdg

DESCRIPTION="Your handy, infinite brainstorming tool!"
HOMEPAGE="https://apps.kde.org/drawy/"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

# order the kf depends in the order of which they get manged in the CMakeLists.txt
DEPEND="
	>=kde-frameworks/kcrash-${KFMIN}:6
	>=kde-frameworks/kcoreaddons-${KFMIN}:6
	>=kde-frameworks/kwidgetsaddons-${KFMIN}:6
	>=kde-frameworks/kconfig-${KFMIN}:6
	>=kde-frameworks/kconfigwidgets-${KFMIN}:6
	>=kde-frameworks/kxmlgui-${KFMIN}:6
	>=kde-frameworks/kiconthemes-${KFMIN}:6
	>=kde-frameworks/ki18n-${KFMIN}:6
	>=kde-frameworks/syntax-highlighting-${KFMIN}:6
	>=kde-frameworks/sonnet-${KFMIN}:6

	>=kde-frameworks/kcolorscheme-${KFMIN}:6
	app-arch/zstd
"
RDEPEND="${DEPEND}"
