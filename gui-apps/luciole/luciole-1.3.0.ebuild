# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{13..14} )

inherit meson optfeature python-any-r1 toolchain-funcs xdg

DESCRIPTION="Native Wayland file manager using Noctalia rendering and controls"
HOMEPAGE="https://github.com/noctalia-dev/luciole"

if [[ ${PV} == *9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/noctalia-dev/luciole.git"
else
	SRC_URI="https://github.com/noctalia-dev/luciole/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
	KEYWORDS="~amd64"
fi

LICENSE="MIT"
SLOT="0"
IUSE="debug test"
RESTRICT="!test? ( test )"

COMMON_DEPEND="
	>=dev-cpp/tomlplusplus-3.4.0
	app-arch/libarchive:=
	app-arch/xz-utils
	dev-libs/glib:2
	dev-libs/libxml2:2=
	dev-libs/wayland
	gnome-base/librsvg:2
	media-libs/fontconfig:1.0
	media-libs/freetype:2
	media-libs/harfbuzz:=
	media-libs/libglvnd
	media-libs/libpng:=
	net-misc/curl
	sys-apps/acl
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/libxkbcommon
	x11-libs/pango
"
DEPEND="
	${COMMON_DEPEND}
	>=dev-libs/stb-20240201
	>=dev-libs/wayland-protocols-1.49
	dev-cpp/nlohmann_json
	test? (
		gui-libs/gdk-pixbuf-loader-webp
		media-libs/libavif[gdk-pixbuf]
		media-libs/libjxl[gdk-pixbuf]
		media-libs/libwebp:=
		x11-libs/gdk-pixbuf:2[jpeg]
	)
"
RDEPEND="
	${COMMON_DEPEND}
	gnome-base/dconf
	gnome-base/gsettings-desktop-schemas
	gnome-base/gvfs
	x11-misc/shared-mime-info
"
BDEPEND="
	dev-util/wayland-scanner
	virtual/pkgconfig
	test? (
		${PYTHON_DEPS}
		app-arch/7zip
		app-text/poppler[utils]
		dev-libs/glib:2
		media-video/ffmpeg[libaom,x264]
		sys-apps/dbus
	)
"

pkg_pretend() {
	[[ ${MERGE_TYPE} != binary ]] && tc-check-min_ver gcc 14
}

pkg_setup() {
	[[ ${MERGE_TYPE} == binary ]] && return
	tc-check-min_ver gcc 14
	use test && python-any-r1_pkg_setup
}

src_configure() {
	local revision=v${PV}
	[[ ${PV} == *9999 ]] && revision=${EGIT_VERSION}

	local emesonargs=(
		$(meson_feature test tests)
		$(meson_use !debug b_ndebug)
		-Dbenchmarks=false
		-Dbuild_revision="${revision}"
		-Dnative_optimizations=false
	)
	meson_src_configure
}

src_test() {
	# tests create user namespaces (/proc/*/uid_map) and run thumbnailers
	# through bwrap, neither of which works under the sandbox
	local -x SANDBOX_ON=0
	meson_src_test
}

src_install() {
	meson_src_install
	rm -r "${ED}"/usr/share/licenses || die
	dodoc -r docs/user
}

pkg_postinst() {
	xdg_pkg_postinst

	elog "To use ${PN} as the xdg-desktop-portal file chooser, add"
	elog "  org.freedesktop.impl.portal.FileChooser=${PN};gtk"
	elog "to the [preferred] section of your portals.conf."

	optfeature_header "Install optional GVfs backends:"
	optfeature "SMB shares" "gnome-base/gvfs[samba]"
	optfeature "SFTP" "gnome-base/gvfs[sftp]"
	optfeature "WebDAV" "gnome-base/gvfs[http] net-libs/glib-networking[ssl]"
	optfeature "DNS-SD discovery" "gnome-base/gvfs[zeroconf]"
	optfeature "removable drives" "gnome-base/gvfs[udisks]"
	optfeature "admin:// access" "gnome-base/gvfs[policykit]"
	optfeature "iOS devices" "gnome-base/gvfs[ios]"

	optfeature_header
	optfeature "video thumbnails and metadata" media-video/ffmpeg
	optfeature "video filmstrip thumbnails" media-video/ffmpegthumbnailer
	optfeature "PDF thumbnails and metadata" "app-text/poppler[utils]"
	optfeature "encrypted 7z archives" app-arch/7zip
	optfeature "syntax highlighting in previews" sys-apps/bat
	optfeature "sandboxed external thumbnailers" sys-apps/bubblewrap
	optfeature "WebP images" gui-libs/gdk-pixbuf-loader-webp
	optfeature "AVIF images" "media-libs/libavif[gdk-pixbuf]"
	optfeature "HEIF images" "media-libs/libheif[gdk-pixbuf]"
	optfeature "JPEG XL images" "media-libs/libjxl[gdk-pixbuf]"
}
