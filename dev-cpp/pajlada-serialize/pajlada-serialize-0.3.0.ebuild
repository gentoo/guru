# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="c++ serialize/deserialize helper functions based on rapidjson"
HOMEPAGE="https://github.com/pajlada/serialize"
SRC_URI="https://github.com/pajlada/serialize/archive/refs/tags/v${PV}.tar.gz
	->	${P}.tar.gz"

inherit cmake flag-o-matic

S="${WORKDIR}/serialize-${PV}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

DEPEND="
	dev-libs/rapidjson
	test? ( dev-cpp/gtest )
"
RDEPEND="${DEPEND}"
IUSE="test"
RESTRICT="!test? ( test )"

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

src_prepare()
{
	# fix tests build failures - https://github.com/pajlada/serialize/issues/73
	sed -i '2i #include <rapidjson/prettywriter.h>\n#include <rapidjson/stringbuffer.h>' \
		tests/src/variant.cpp || die "Sed failed"
	cmake_src_prepare
}

src_configure() {
	local mycmakeargs=(
		-DPAJLADA_SERIALIZE_BUILD_TESTS=$(usex test)
		-DPAJLADA_SERIALIZE_INSTALL=ON
	)
	cmake_src_configure
}
