# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit autotools

DESCRIPTION="Scaleable remake of LBreakout2 : Breakout clone written with the SDL2 library"
HOMEPAGE="https://lgames.sourceforge.io/LBreakoutHD/"
SRC_URI="https://sourceforge.net/projects/lgames/files/${PN}/${P}.tar.gz"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64"
IUSE="nls"

DEPEND="
	media-libs/libsdl2[joystick,sound,video]
	media-libs/sdl2-mixer[wav]
	media-libs/sdl2-image[jpeg,png]
	media-libs/sdl2-ttf[X]
	nls? ( sys-devel/gettext )
"
RDEPEND="${DEPEND}"

src_prepare() {
	default

	# Gentoo bug #989139 - upstream https://sourceforge.net/p/lgames/bugs/118/
	sed -i -e 's/AM_INIT_AUTOMAKE/AM_INIT_AUTOMAKE\nAM_PROG_AR/g' configure.ac || die "Sed failed"

	eautoreconf
}

src_configure() {
	econf \
		--localedir="${EPREFIX}"/usr/share/locale \
		$(use_enable nls)
}

src_install() {
	default

	cd "${D}"
	# remove global highscores world writable file
	# the game will fallback to highscores file in user ~
	rm var/lib/lbreakouthd.hscr || die "rm failed"
	rmdir -p var/lib || die "rmdir failed"
}
