# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit autotools

DESCRIPTION="An open source Remote Desktop Protocol server; connector for local Xorg session"
HOMEPAGE="https://www.xrdp.org/"
SRC_URI="https://github.com/neutrinolabs/${PN}/releases/download/v${PV}/${P}.tar.gz"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64 ~x86"
IUSE="cpu_flags_x86_sse2 opengl test"
#RESTRICT="!test? ( test )"
RESTRICT="test"

RDEPEND="
	>=net-misc/xrdp-0.10.5:=
	x11-base/xorg-server:=
	opengl? (
		media-libs/libepoxy
		media-libs/libglvnd
		x11-libs/libdrm
	)
"
DEPEND=${RDEPEND}
BDEPEND="
	virtual/pkgconfig
	cpu_flags_x86_sse2? ( dev-lang/nasm )
	test? (
		x11-apps/xdpyinfo
		x11-base/xorg-server
	)
"

src_prepare() {
	default
	eautoreconf
}

src_configure() {
	econf $(use_enable opengl glamor) $(use_with cpu_flags_x86_sse2 simd)
}

src_install() {
	default
	find "${ED}" -name '*.la' -type f -delete || die
}
