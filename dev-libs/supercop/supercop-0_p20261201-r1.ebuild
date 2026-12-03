# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake flag-o-matic

if [[ ${PV} == 9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/monero-project/supercop.git"
	EGIT_BRANCH=monero
else
	MY_REV="633500ad8c8759995049ccd022107d1fa8a1bbc9"
	SRC_URI="https://github.com/monero-project/supercop/archive/${MY_REV}.tar.gz -> ${PN}-${MY_REV}.tar.gz"
	KEYWORDS="-* ~amd64"
	S="${WORKDIR}"/${PN}-${MY_REV}
fi

DESCRIPTION="Fast cryptographic operations for Monero wallets"
HOMEPAGE="https://github.com/monero-project/supercop"

LICENSE="BSD"
SLOT="0"

src_configure() {
	append-flags -fPIC #785376
	append-ldflags -Wl,-z,noexecstack
	cmake_src_configure
}
