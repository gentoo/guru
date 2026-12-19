# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="simple C++ signal library"
HOMEPAGE="https://github.com/pajlada/signals"
SRC_URI="https://github.com/pajlada/signals/archive/refs/tags/v${PV}.tar.gz
	->	${P}.tar.gz"

inherit cmake flag-o-matic

S="${WORKDIR}/signals-${PV}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

DEPEND="test? ( dev-cpp/gtest )"

pkg_pretend() {
	if [[ ${MERGE_TYPE} != binary ]]; then
		if ! test-flag-CXX -std=c++17; then
			eerror "${P} requires C++17-capable C++ compiler. Your current compiler"
			eerror "does not seem to support -std=c++17 option. Please upgrade your compiler"
			eerror "to gcc-11 or an equivalent version supporting C++17."
			die "Currently active compiler does not support -std=c++17"
		fi
	fi
}

src_configure() {
	local mycmakeargs=(
		-DPAJLADA_SIGNALS_BUILD_TESTS=$(usex test)
		-DPAJLADA_SIGNALS_INSTALL=ON
	)
	cmake_src_configure
}

src_test() {
	cd "${BUILD_DIR}/tests" || die "cd failed"
	./signals-test || die "tests run failed"
}
