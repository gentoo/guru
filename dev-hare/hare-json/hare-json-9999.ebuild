# Copyright 2022-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit toolchain-funcs

if [[ "${PV}" == 9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://git.sr.ht/~sircmpwn/hare-json"
	SLOT="0"
else
	SRC_URI="https://git.sr.ht/~sircmpwn/hare-json/archive/${PV}.tar.gz -> ${P}.tar.gz"
	SLOT="0/${PV}"

	KEYWORDS="~amd64 ~arm64 ~riscv"
fi

DESCRIPTION="JSON support for Hare"
HOMEPAGE="https://git.sr.ht/~sircmpwn/hare-json"

LICENSE="MPL-2.0"

DEPEND=">=dev-lang/hare-0.26.0"
RDEPEND="${DEPEND}"

src_configure() {
	sed -i 's;^PREFIX=.*;PREFIX=/usr;' Makefile || die

	tc-export AS LD CC AR
}
