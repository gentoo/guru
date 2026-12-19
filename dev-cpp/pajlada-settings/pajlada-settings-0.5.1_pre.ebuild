# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="C++ Settings library"
HOMEPAGE="https://github.com/pajlada/settings"
SETTINGS_COMMIT="ddf880fd64e987c6bc71d45e394a96c322c1732d"
SRC_URI="https://github.com/pajlada/settings/archive/${SETTINGS_COMMIT}.tar.gz
	-> ${P}.tar.gz"

inherit cmake flag-o-matic

S="${WORKDIR}/settings-${SETTINGS_COMMIT}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

DEPEND="
	dev-cpp/pajlada-signals
	dev-cpp/pajlada-serialize
	dev-libs/rapidjson
	test? ( dev-cpp/gtest )
"
RDEPEND="${DEPEND}"

pkg_pretend() {
	if [[ ${MERGE_TYPE} != binary ]]; then
		if ! test-flag-CXX -std=c++20; then
			eerror "${P} requires C++20-capable C++ compiler. Your current compiler"
			eerror "does not seem to support -std=c++20 option. Please upgrade your compiler"
			eerror "to gcc-11 or an equivalent version supporting C++20."
			die "Currently active compiler does not support -std=c++20"
		fi
	fi
}

src_prepare() {
	# bug #936966
	sed 's/-Werror[^[:space:])"]*//' -i CMakeLists.txt || die "Sed Werror broke !"

	cmake_src_prepare
}

src_configure() {
	local mycmakeargs=(
		-DPAJLADA_SETTINGS_BUILD_TESTS=$(usex test)
		-DPAJLADA_SETTINGS_USE_CONAN=OFF
	)

	cmake_src_configure
}
