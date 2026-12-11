# Copyright 2025-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit go-module systemd verify-sig

DESCRIPTION="Weighs the soul of incoming HTTP requests to stop AI crawlers"
HOMEPAGE="
	https://anubis.techaro.lol/
	https://github.com/TecharoHQ/anubis
"
SRC_URI="
	https://github.com/TecharoHQ/anubis/releases/download/v${PV}/anubis-src-vendor-npm-${PV}.tar.gz
	verify-sig? (
		https://github.com/TecharoHQ/anubis/releases/download/v${PV}/DIGEST.sha512.asc -> ${P}.sha512.asc
	)
"
S="${WORKDIR}/anubis-src-vendor-npm-${PV}"

LICENSE="Apache-2.0 BSD MIT OFL-1.1"
SLOT="0"
KEYWORDS="~amd64"

DOCS=( README.md data docs/docs )

RDEPEND="acct-user/anubis"
BDEPEND="
	>=dev-lang/go-1.27.3
	verify-sig? ( sec-keys/openpgp-keys-anubis )
"

VERIFY_SIG_OPENPGP_KEY_PATH="/usr/share/openpgp-keys/anubis.asc"

src_unpack() {
	if use verify-sig; then
		pushd "${DISTDIR}" || die
		verify-sig_verify_signed_checksums ${P}.sha512.asc openssl-dgst \
			anubis-src-vendor-npm-${PV}.tar.gz
		popd || die
	fi

	go-module_src_unpack
}

src_prepare() {
	default
	find docs/docs -name _category_.json -delete || die
}

src_compile() {
	emake prebaked-build
}

src_test() {
	local -x DONT_USE_NETWORK=1
	ego test ./...
}

src_install() {
	dobin var/anubis
	newbin var/robots2policy anubis-robots2policy
	systemd_dounit run/anubis@.service

	newinitd run/openrc/anubis.initd anubis
	newconfd run/openrc/anubis.confd anubis

	insinto /etc/anubis
	doins run/default.env

	find data -name '*.go' -delete || die
	einstalldocs
}
