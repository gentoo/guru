# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES=""

RUST_MIN_VER=1.89.0
DISTUTILS_EXT=1
DISTUTILS_USE_PEP517=maturin
PYTHON_COMPAT=( python3_{13..15} )

inherit cargo distutils-r1

MY_P="${PN%-*}-python-v${PV}"
TEST_SUITE_COMMIT="c03f61e290a7f2d36f31ec16d2570c391c594797"
TEST_SUITE_PN="JSON-Schema-Test-Suite"
REFER_SUITE_COMMIT="a13bcf6495e8e4d2f33f136c50d914021995eafa"
REFER_SUITE_PN="referencing-suite"

DESCRIPTION="A high-performance JSON Schema validator for Rust"
HOMEPAGE="https://github.com/Stranger6667/jsonschema"
SRC_URI="
	https://github.com/Stranger6667/jsonschema/archive/refs/tags/python-v${PV}.tar.gz -> ${P}.gh.tar.gz
	https://codeberg.org/bakedsnake/guru-distfiles/releases/download/${P}/${MY_P}-crates.tar.xz
	test? (
		https://github.com/json-schema-org/${TEST_SUITE_PN}/archive/${TEST_SUITE_COMMIT}.tar.gz
		-> ${TEST_SUITE_PN}-${TEST_SUITE_COMMIT}.tar.gz
		https://github.com/python-jsonschema/${REFER_SUITE_PN}/archive/${REFER_SUITE_COMMIT}.tar.gz
		-> ${REFER_SUITE_PN}-${REFER_SUITE_COMMIT}.tar.gz
	)
"
S="${WORKDIR}/${MY_P}"

LICENSE="MIT"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD CDLA-Permissive-2.0
	ISC MIT MIT-0 MPL-2.0 Unicode-3.0 ZLIB
"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

PATCHES=( "${FILESDIR}"/crates.patch )

BDEPEND="
	test? (
		dev-python/flask[${PYTHON_USEDEP}]
	)
"

EPYTEST_PLUGINS=( hypothesis )

distutils_enable_tests pytest

python_compile() {
	pushd crates/"${PN/rs/py/}" > /dev/null || die
	distutils-r1_python_compile
}

src_test() {
	# required to force cargo tests
	cargo_src_test
}

src_prepare() {
	ln -s "${WORKDIR}/vendor" "${S}/" || die

	sed -i "${ECARGO_HOME}/config.toml" \
		-e '/source.crates-io/d' \
		-e '/replace-with = "gentoo"/d' \
		-e '/local-registry = "\/nonexistent"/d'  || die

	cat >> "${ECARGO_HOME}/config.toml" <<-EOF || die
	[source.crates-io]
	replace-with = "vendored-sources"

	[source.vendored-sources]
	directory = "${WORKDIR}/vendor"
	EOF

	# Upstream pins specific commits for test suites
	if use test; then
		rmdir "crates/${PN%-*}/tests/suite" \
			"crates/${PN/rs/referencing/}/tests/suite" \
			|| die "Failed to remove empty suites"

		# test suite is a git submodule in this directory
		mv "${WORKDIR}/${TEST_SUITE_PN}-${TEST_SUITE_COMMIT}" \
			"crates/${PN%-*}/tests/suite/" || die

		# reference suite is a git submodule in this directory
		mv "${WORKDIR}/${REFER_SUITE_PN}-${REFER_SUITE_COMMIT}" \
			"crates/${PN/rs/referencing/}/tests/suite/" || die
	fi

	distutils-r1_src_prepare
}
