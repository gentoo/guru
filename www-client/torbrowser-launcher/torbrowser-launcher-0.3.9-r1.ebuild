# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{13..14} )

inherit distutils-r1 optfeature readme.gentoo-r1 xdg

DESCRIPTION="A program to help you securely download and run Tor Browser"
HOMEPAGE="https://gitlab.torproject.org/tpo/applications/torbrowser-launcher"
SRC_URI="https://gitlab.torproject.org/tpo/applications/torbrowser-launcher/-/archive/v${PV}/${PN}-v${PV}.tar.bz2 -> ${P}.tar.bz2"

S="${WORKDIR}/${PN}-v${PV}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

# Copied from `www-client/firefox-bin::gentoo`'s `RDEPEND`
BROWSER_RDEPEND="
	|| (
		media-libs/libpulse
		media-sound/apulse
	)
	>=app-accessibility/at-spi2-core-2.46.0:2
	>=dev-libs/glib-2.26:2
	media-libs/alsa-lib
	media-libs/fontconfig
	>=media-libs/freetype-2.4.10
	media-video/ffmpeg
	sys-apps/dbus
	virtual/freedesktop-icon-theme
	>=x11-libs/cairo-1.10[X]
	x11-libs/gdk-pixbuf:2
	>=x11-libs/gtk+-3.11:3[X]
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXcursor
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXi
	x11-libs/libXrandr
	x11-libs/libXrender
	x11-libs/libxcb
	>=x11-libs/pango-1.22.0
"
RDEPEND="
	dev-python/gpgmepy[${PYTHON_USEDEP}]
	dev-python/packaging[${PYTHON_USEDEP}]
	dev-python/pyside:6[core,gui,widgets,${PYTHON_USEDEP}]
	dev-python/requests[${PYTHON_USEDEP}]
	${BROWSER_RDEPEND}
"
DEPEND="
	dev-python/distro[${PYTHON_USEDEP}]
"
BDEPEND="
	sys-devel/gettext
"

DISABLE_AUTOFORMATTING=y
DOC_CONTENTS="\
Tor Browser will run as an X11 program on Wayland environments by default.
To run the browser natively under Wayland, set the MOZ_ENABLE_WAYLAND=1 environment variable.
See also: https://gitlab.torproject.org/tpo/applications/tor-browser/-/work_items/42645"

distutils_enable_tests import-check

src_install() {
	distutils-r1_src_install

	rm apparmor/license.txt
	mv apparmor apparmor.d
	insinto /etc
	doins -r apparmor.d

	readme.gentoo_create_doc
}

pkg_postinst() {
	xdg_pkg_postinst

	optfeature "using tor to download the browser" net-vpn/tor
	optfeature "wayland support" x11-libs/gtk+[wayland]

	readme.gentoo_print_elog
}
