# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="An assembler for various ARM and MIPS platforms"
HOMEPAGE="https://github.com/Kingcom/armips/"

SRC_URI="https://github.com/Kingcom/armips/archive/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

PATCHES=(
	"${FILESDIR}/armips-0.11.0-fix-gcc13.patch"
	"${FILESDIR}/armips-0.11.0-fix-gcc16.patch"
	"${FILESDIR}/armips-0.11.0-cmake4.patch"
)

src_prepare() {
	# Silence CMake 3 warning
	rm ext/tinyformat/CMakeLists.txt || die
	cmake_src_prepare
}

src_install() {
	einstalldocs
	dobin "${BUILD_DIR}/armips"
	dodoc Readme.md
}
