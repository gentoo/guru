# Copyright 2022-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit toolchain-funcs

if [[ "${PV}" == "9999" ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://git.sr.ht/~sircmpwn/himitsu-ssh"
else
	SRC_URI="https://git.sr.ht/~sircmpwn/himitsu-ssh/archive/${PV}.tar.gz -> ${P}.tar.gz"
	# re-keyword after https://codeberg.org/gentoo/gentoo/pulls/2584
	#KEYWORDS="~amd64"
fi

DESCRIPTION="SSH integration for Himitsu"
HOMEPAGE="https://git.sr.ht/~sircmpwn/himitsu-ssh"
LICENSE="GPL-3"
SLOT="0"

RDEPEND="
	>=app-admin/himitsu-0.11:=
	>=dev-hare/hare-ssh-0.26.3:=
	>=dev-hare/hare-ev-0.26.3:=
"
DEPEND="
	${RDEPEND}
	>=dev-lang/hare-0.26.0:=
"
BDEPEND="app-text/scdoc"

RESTRICT="test" # no tests

# All binaries are hare-built
QA_FLAGS_IGNORED=".*"

src_configure() {
	sed -i 's;^PREFIX=.*;PREFIX=/usr;' Makefile || die

	tc-export AS LD CC AR
}
