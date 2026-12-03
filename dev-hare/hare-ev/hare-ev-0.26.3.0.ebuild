# Copyright 2022-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit toolchain-funcs

if [[ "${PV}" == 9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://git.sr.ht/~sircmpwn/hare-ev"
	SLOT="0"
else
	SRC_URI="https://git.sr.ht/~sircmpwn/hare-ev/archive/${PV}.tar.gz -> ${P}.tar.gz"
	SLOT="0/${PV}"

	# keyword after https://codeberg.org/gentoo/gentoo/pulls/2584
	#KEYWORDS="~amd64 ~arm64 ~riscv"
fi

DESCRIPTION="Event loop for Hare"
HOMEPAGE="https://git.sr.ht/~sircmpwn/hare-ev"

LICENSE="MPL-2.0"

DEPEND=">=dev-lang/hare-0.26.3"
RDEPEND="${DEPEND}"

src_prepare() {
	default

	sed -i 's;^PREFIX=.*;PREFIX=/usr;' Makefile || die
}

src_configure() {
	tc-export AS LD CC AR
}
