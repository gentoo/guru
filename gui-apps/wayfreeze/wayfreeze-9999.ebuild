# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cargo

DESCRIPTION="Tool to freeze the screen of a Wayland compositor "
HOMEPAGE="https://github.com/Jappie3/wayfreeze"

if [[ ${PV} == 9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/Jappie3/wayfreeze.git"
else
	SRC_URI="
		https://github.com/Jappie3/wayfreeze/archive/refs/tags/${PV}.tar.gz -> ${P}.gh.tar.gz
		${CARGO_CRATE_URIS}
	"
	KEYWORDS="~amd64"
fi

LICENSE="AGPL-3"
# Dependent crate licenses
LICENSE+=" MIT Unicode-3.0"
SLOT="0"

DEPEND="x11-libs/libxkbcommon"
RDEPEND="${DEPEND}"

src_unpack() {
	if [[ ${PV} == 9999 ]] ; then
		git-r3_src_unpack
		pushd "${S}" || die
		cargo_live_src_unpack
		popd
	else
		cargo_src_unpack
	fi
}

src_install() {
	cargo_src_install
	einstalldocs
}
