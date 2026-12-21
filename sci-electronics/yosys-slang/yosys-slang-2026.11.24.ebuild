# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

MY_PV="2026-11-24"

inherit cmake

DESCRIPTION="SystemVerilog frontend for Yosys"
HOMEPAGE="https://github.com/povik/sv-elab"
SRC_URI="https://github.com/povik/sv-elab/archive/refs/tags/${MY_PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/sv-elab-${MY_PV}"

LICENSE="ISC public-domain"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	>=sci-electronics/slang-12.1:=
	<sci-electronics/slang-12.2
	>=sci-electronics/yosys-0.69
"
DEPEND="
	>=dev-libs/libfmt-12
	${RDEPEND}
"

PATCHES=( "${FILESDIR}"/${PN}-${PV}-external-libs.patch )

src_prepare() {
	cmake_src_prepare
}

src_configure() {
	local mycmakeargs=(
		-DBUILD_AS_PLUGIN=ON
		-DUSE_EXTERNAL_FMT=ON
		-DYOSYS_SLANG_REVISION="${PV}"
	)
	cmake_src_configure
}
