# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit xdg

DESCRIPTION="Posy's cursor theme, made scalable with SVGs"
HOMEPAGE="https://github.com/Morxemplum/posys-cursor-scalable"

SRC_URI="
	https://github.com/Morxemplum/posys-cursor-scalable/releases/download/v${PV}/plasma_black_v${PV}.tar.gz
	https://github.com/Morxemplum/posys-cursor-scalable/releases/download/v${PV}/plasma_white_v${PV}.tar.gz
	mono? (
		https://github.com/Morxemplum/posys-cursor-scalable/releases/download/v${PV}/plasma_mono_v${PV}.tar.gz
		https://github.com/Morxemplum/posys-cursor-scalable/releases/download/v${PV}/plasma_mono_black_v${PV}.tar.gz
	)
"
S="${WORKDIR}"

LICENSE="CC-BY-NC-4.0"
SLOT="0"
KEYWORDS="~amd64"
IUSE="mono"

# This ebuild does not install any binaries
RESTRICT="binchecks strip"

src_install() {
	insinto /usr/share/icons/
	doins -r posys_cursor_scalable{,_black}
	use mono && doins -r posys_cursor_scalable_mono{,_black}
}
