# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cargo

DESCRIPTION="Transfer data offline via QR codes"
HOMEPAGE="https://codeberg.org/blast/blastqr"
SRC_URI="https://codeberg.org/blast/${PN}/archive/v${PV}.tar.gz -> ${P}.tar.gz"
SRC_URI+=" https://github.com/gentoo-crate-dist/${PN}/releases/download/v${PV}/${P}-crates.tar.xz"

S="${WORKDIR}/${PN}"

LICENSE="AGPL-3+"
# Dependent crate licenses
LICENSE+=" Apache-2.0 BSD ISC MIT Unicode-3.0 ZLIB"
SLOT="0"
KEYWORDS="~amd64"

src_compile() {
	pushd cli || die
	cargo_src_compile
}

src_install() {
	pushd cli || die
	cargo_src_install

	local DOCS=("README.md")
	einstalldocs
}
