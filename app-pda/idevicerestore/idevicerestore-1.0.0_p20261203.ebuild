# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit autotools

MY_COMMIT=1e04e19a4d3832cfadd3aaaefdba1531fa212b27

DESCRIPTION="Restore/upgrade firmware of iOS devices"
HOMEPAGE="
	https://libimobiledevice.org/
	https://github.com/libimobiledevice/idevicerestore
"
SRC_URI="https://github.com/libimobiledevice/idevicerestore/archive/${MY_COMMIT}/${P}.tar.gz"
S="${WORKDIR}"/${PN}-${MY_COMMIT}

LICENSE="LGPL-3"
SLOT="0"
KEYWORDS="~amd64"

DEPEND="
	>=app-pda/libimobiledevice-1.4.0:=
	app-pda/libimobiledevice-glue:=
	app-pda/libirecovery:=
	app-pda/libplist:=
	app-pda/libtatsu:=
	app-pda/libusbmuxd:=
	dev-libs/libzip:=
	net-misc/curl:=
	virtual/zlib:=
"
RDEPEND="${DEPEND}"
BDEPEND="virtual/pkgconfig"

src_prepare() {
	default
	echo ${PV}-${MY_COMMIT} > .tarball-version || die
	eautoreconf
}
