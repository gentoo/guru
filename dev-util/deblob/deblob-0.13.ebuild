# Copyright 2021-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit toolchain-funcs

MY_TEST_V="0.13"

if [[ "${PV}" == *9999* ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://anongit.hacktivis.me/git/deblob.git"
else
	VERIFY_SIG_METHOD=signify
	inherit verify-sig

	SRC_URI="
		https://distfiles.hacktivis.me/releases/deblob/${P}.tar.gz
		test? ( https://distfiles.hacktivis.me/releases/deblob-test/deblob-test-${MY_TEST_V}.tar.gz )
		verify-sig? (
			https://distfiles.hacktivis.me/releases/deblob/${P}.tar.gz.sign
			test? ( https://distfiles.hacktivis.me/releases/deblob-test/deblob-test-${MY_TEST_V}.tar.gz.sign )
		)
	"
	#KEYWORDS="~amd64 ~arm64 ~riscv"

	VERIFY_SIG_OPENPGP_KEY_PATH="/usr/share/signify-keys/signify-keys-lanodan-2026.pub"
fi

DESCRIPTION="remove binary executables from a directory"
# permalink
HOMEPAGE="https://hacktivis.me/projects/deblob"

LICENSE="BSD"
SLOT="0"
IUSE="test"
RESTRICT="!test? ( test )"

BDEPEND="
	>=dev-lang/hare-0.26.3:=
	>=dev-hare/hare-json-0.25.2.0
"
if [[ "${PV}" != *9999* ]]; then
	BDEPEND="${BDEPEND} verify-sig? ( sec-keys/signify-keys-lanodan:2026 )"
fi

# built by hare
QA_FLAGS_IGNORED="usr/bin/deblob"

src_unpack() {
	if [[ "${PV}" != 9999 ]]
	then
		if use verify-sig; then
			# Too many levels of symbolic links
			cp "${DISTDIR}/${P}.tar.gz"{,.sign} "${WORKDIR}" || die
			verify-sig_verify_detached "${P}.tar.gz" "${P}.tar.gz.sign"

			if use test; then
				cp "${DISTDIR}/deblob-test-${MY_TEST_V}.tar.gz"{,.sign} "${WORKDIR}" || die
				verify-sig_verify_detached "deblob-test-${MY_TEST_V}.tar.gz" "deblob-test-${MY_TEST_V}.tar.gz.sign"
			fi
		fi

		default

		if use test; then
			rm -r "${WORKDIR}/${P}/test" || die
			mv "${WORKDIR}/deblob-test-${MY_TEST_V}" "${WORKDIR}/${P}/test" || die
		fi
	else
		git-r3_src_unpack
	fi
}

src_configure() {
	tc-export AR AS CC LD
	export PREFIX="${EPREFIX}/usr"
	export HAREFLAGS="-a ${CHOST//-*}"
}
