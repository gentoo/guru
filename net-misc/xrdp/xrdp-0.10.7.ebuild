# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit autotools optfeature systemd

DESCRIPTION="An open source Remote Desktop Protocol server"
HOMEPAGE="https://www.xrdp.org/"
SRC_URI="https://github.com/neutrinolabs/xrdp/releases/download/v${PV}/${P}.tar.gz"

LICENSE="Apache-2.0 GPL-2+ MIT"
SLOT="0"
KEYWORDS="~amd64 ~x86"
IUSE="aac debug freetype fuse imlib jpeg kerberos lame openh264 opus pam test x264"
# "--enable-pam" and "--enable-kerberos" are mutually exclusive
REQUIRED_USE="^^ ( kerberos pam )"

RESTRICT="!test? ( test )"

RDEPEND="
	acct-user/xrdp
	>=dev-libs/openssl-0.9.8:=
	x11-libs/libX11
	x11-libs/libXfixes
	x11-libs/libXrandr
	>=x11-libs/pixman-0.1.0
	aac? ( >=media-libs/fdk-aac-0.1.0:= )
	freetype? ( >=media-libs/freetype-2.8.0:2 )
	fuse? ( >=sys-fs/fuse-3.1.0:3= )
	imlib? ( >=media-libs/imlib2-1.4.5[png] )
	jpeg? ( media-libs/libjpeg-turbo:= )
	kerberos? ( virtual/krb5 )
	lame? ( media-sound/lame )
	openh264? ( >=media-libs/openh264-2.0.0:= )
	opus? ( media-libs/opus )
	pam? ( sys-libs/pam )
	x264? ( media-libs/x264:= )
"
DEPEND="${RDEPEND}
	test? (
		>=dev-libs/check-0.10.0
		dev-util/cmocka
	)
"
BDEPEND="
	dev-lang/nasm
	dev-libs/openssl
	virtual/pkgconfig
"

PATCHES=( "${FILESDIR}"/${PN}-0.10.7-no-werror.patch )

src_prepare() {
	default
	eautoreconf
}

src_configure() {
	local myconf=(
		--enable-strict-locations
		--localstatedir="${EPREFIX}"/var
		--with-systemdsystemunitdir="$(systemd_get_systemunitdir)"

		--enable-pam-config=arch
		$(use_enable pam)
		$(use_enable kerberos)

		--enable-ipv6
		--enable-pixman
		--enable-utmp
		--enable-vsock
		--with-freetype2=$(usex freetype)
		--with-imlib2=$(usex imlib)
		$(use_enable aac fdkaac)
		$(use_enable debug devel-logging)
		$(use_enable debug devel-streamcheck)
		$(use_enable fuse)
		$(use_enable jpeg tjpeg)
		$(use_enable lame mp3lame)
		$(use_enable openh264)
		$(use_enable opus)
		$(use_enable x264)
	)

	econf "${myconf[@]}"
}

src_install() {
	default

	find "${ED}" -name '*.la' -type f -delete || die
	find "${ED}" -name '*.a' -type f -delete || die

	# https://github.com/neutrinolabs/xrdp/wiki/Running-the-xrdp-process-as-non-root
	fowners xrdp:xrdp /etc/xrdp/{cert.pem,key.pem}
	fowners root:xrdp /etc/xrdp/rsakeys.ini
	fperms 640 /etc/xrdp/{cert.pem,key.pem,rsakeys.ini}

	# Use our startwm.sh
	exeinto /etc/xrdp
	doexe "${FILESDIR}"/startwm.sh

	newinitd "${FILESDIR}"/xrdp.initd xrdp
	newinitd "${FILESDIR}"/xrdp-sesman.initd xrdp-sesman
}

pkg_postinst() {
	optfeature_header "Various session types require different backend implementations:"
	optfeature "sesman-Xvnc" "net-misc/tigervnc[server,xorgmodule]"
	optfeature "sesman-Xorgrdp" "net-misc/xorgxrdp"
}
