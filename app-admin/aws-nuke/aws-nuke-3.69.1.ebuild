# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit go-module

DESCRIPTION="Tool for removing all resources from an AWS account"
HOMEPAGE="https://aws-nuke.ekristen.dev/"

SRC_URI="
	https://github.com/ekristen/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	https://github.com/dm1chalak/distfiles/releases/download/${P}-deps/${P}-deps.tar.xz
"

BDEPEND=">=dev-lang/go-1.26.1"

LICENSE="MIT"
LICENSE+=" Apache-2.0 BSD-2 BSD MIT"
SLOT="0"
KEYWORDS="~amd64"

src_compile() {
	ego build -ldflags "-X 'github.com/ekristen/aws-nuke/v3/pkg/common.SUMMARY=v${PV}'"
}

src_install() {
	dobin ${PN}
	einstalldocs
}
