# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit autotools

DESCRIPTION="Userspace block device driver"
HOMEPAGE="https://github.com/ublk-org/ublksrv"
SRC_URI="https://github.com/ublk-org/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~x86"

IUSE="debug iscsi nbd nfs"

# ublksrv requires the LIBNFS_API_V2 and corresponding API, added
# in net-fs/libnfs-6.0.0
# ublksrv requires sys-libs/liburing-2.2+io_uring_prep_sendmsg_zc
# for zerocopy

DEPEND="
	nbd? ( >=net-libs/gnutls-2.12.0:= )
	iscsi? ( net-libs/libiscsi )
	nfs? ( >=net-fs/libnfs-6.0.0:= )
	>=sys-libs/liburing-2.3:=
"
RDEPEND="${DEPEND}"
BDEPEND="
	>=sys-kernel/linux-headers-6.0
	virtual/pkgconfig
"

# Requires udev_blk be manually loaded and udev rules
# to set device permissions to work
RESTRICT="test"

PATCHES=(
	"${FILESDIR}/${PN}-1.9-Fix-iSCSI-configuration.patch"
)

src_prepare() {
	default
	eautoreconf
}

src_configure() {
	local myeconfargs=(
		$(use_enable debug)
		$(use_with iscsi libiscsi)
		$(use_with nbd gnutls)
		$(use_with nfs libnfs)
	)

	econf "${myeconfargs[@]}"
}

src_install() {
	default

	find "${ED}" -name '*.la' -delete || die
}

pkg_postinst() {
	elog "Neither ublk_drv autoloading nor udev rules are"
	elog "provided or installed for unpriviliged users."
	elog ""
	ewarn "The ublk daemon must not share a mount namespace"
	ewarn "with any process that uses the ublk block device"
	ewarn "Run the daemon in its own mount namespace"
	ewarn "by launching it under \"unshare --mount\""
}
