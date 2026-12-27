# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES=""

RUST_MIN_VER="1.97.1"
PYTHON_COMPAT=( python3_{13..15} )

inherit cargo meson python-any-r1

SKIA_VER="0.157.0"
SKIA_BIN="skia-binaries-30669978c3f39a73e8a7-x86_64-unknown-linux-gnu-jpegd-jpege-pdf"
DESCRIPTION="GStreamer plugins written in Rust"
HOMEPAGE="https://gitlab.freedesktop.org/gstreamer"
SRC_URI="
	https://github.com/GStreamer/gst-plugins-rs/archive/refs/tags/gstreamer-${PV}.tar.gz
	https://codeberg.org/bakedsnake/guru-distfiles/releases/download/${P}/${P}-crates.tar.xz
	https://github.com/rust-skia/skia-binaries/releases/download/${SKIA_VER}/${SKIA_BIN}.tar.gz
"
S="${WORKDIR}/${PN}-gstreamer-${PV}"
LICENSE="Apache-2.0 MIT MPL-2.0"
# Dependent crate licenses
LICENSE+="
	AGPL-3 Apache-2.0-with-LLVM-exceptions BSD-2 BSD
	CDLA-Permissive-2.0 ISC UoI-NCSA Unicode-3.0 ZLIB
"
SLOT="0"
KEYWORDS="~amd64"

IUSE="audiofx analytics cdg claxon csound elevenlabs
gif gtk4 hsv lewton ffv1 skia speechmatics spotify
test videofx webp"

RDEPEND="
	dev-libs/glib:2
	dev-libs/gobject-introspection
	dev-libs/gobject-introspection-common
	>=media-libs/dav1d-1.5.1:=
	>=media-libs/gstreamer-1.28.10:1.0
	>=media-libs/gst-plugins-bad-1.28.10:1.0
	>=media-libs/gst-plugins-base-1.28.10:1.0
	>=media-libs/vvdec-3.2.0
	>=x11-libs/cairo-1.18.4
	>=x11-libs/pango-1.57.1
	gtk4? (
		>=gui-libs/gtk-4.20.4:4
		>=media-libs/graphene-1.10.8
	)
	skia? (
		>=media-libs/fontconfig-2.18.3
		>=media-libs/freetype-2.14.3
	)
	webp? ( >=media-libs/libwebp-1.6.0:= )
"
DEPEND="${RDEPEND}"
BDEPEND="
	${PYTHON_DEPS}
	dev-build/gn
	dev-lang/nasm
	dev-util/cargo-c
	virtual/pkgconfig
"

RESTRICT="test"

QA_FLAGS_IGNORED="
	/usr/lib64/gstreamer-1.0/libgstrsaudiofx.so
	/usr/lib64/gstreamer-1.0/libgstrsaudioparsers.so
	/usr/lib64/gstreamer-1.0/libgstburn.so
	/usr/lib64/gstreamer-1.0/libgstdemucs.so
	/usr/lib64/gstreamer-1.0/libgstspotify.so
	/usr/lib64/gstreamer-1.0/libgstrsfile.so
	/usr/lib64/gstreamer-1.0/libgstoriginalbuffer.so
	/usr/lib64/gstreamer-1.0/libgstsodium.so
	/usr/lib64/gstreamer-1.0/libgstthreadshare.so
	/usr/lib64/gstreamer-1.0/libgstrsinter.so
	/usr/lib64/gstreamer-1.0/libgststreamgrouper.so
	/usr/lib64/gstreamer-1.0/libgstisobmff.so
	/usr/lib64/gstreamer-1.0/libgstaws.so
	/usr/lib64/gstreamer-1.0/libgstdeepgram.so
	/usr/lib64/gstreamer-1.0/libgstmpegtslive.so
	/usr/lib64/gstreamer-1.0/libgsthlsmultivariantsink.so
	/usr/lib64/gstreamer-1.0/libgsthlssink3.so
	/usr/lib64/gstreamer-1.0/libgsticecast.so
	/usr/lib64/gstreamer-1.0/libgstndi.so
	/usr/lib64/gstreamer-1.0/libgstrsonvif.so
	/usr/lib64/gstreamer-1.0/libgstraptorq.so
	/usr/lib64/gstreamer-1.0/libgstreqwest.so
	/usr/lib64/gstreamer-1.0/libgstrsrtsp.so
	/usr/lib64/gstreamer-1.0/libgstrsrtp.so
	/usr/lib64/gstreamer-1.0/libgstwebrtchttp.so
	/usr/lib64/gstreamer-1.0/libgstrswebrtc.so
	/usr/lib64/gstreamer-1.0/libgsttextaccumulate.so
	/usr/lib64/gstreamer-1.0/libgsttextahead.so
	/usr/lib64/gstreamer-1.0/libgstjson.so
	/usr/lib64/gstreamer-1.0/libgstregex.so
	/usr/lib64/gstreamer-1.0/libgsttextwrap.so
	/usr/lib64/gstreamer-1.0/libgstfallbackswitch.so
	/usr/lib64/gstreamer-1.0/libgstlivesync.so
	/usr/lib64/gstreamer-1.0/libgstdebugseimetainserter.so
	/usr/lib64/gstreamer-1.0/libgsttogglerecord.so
	/usr/lib64/gstreamer-1.0/libgstrstracers.so
	/usr/lib64/gstreamer-1.0/libgsturiplaylistbin.so
	/usr/lib64/gstreamer-1.0/libgstrsclosedcaption.so
	/usr/lib64/gstreamer-1.0/libgstdav1d.so
	/usr/lib64/gstreamer-1.0/libgstrsflv.so
	/usr/lib64/gstreamer-1.0/libgstgif.so
	/usr/lib64/gstreamer-1.0/libgstgtk4.so
	/usr/lib64/gstreamer-1.0/libgstrspng.so
	/usr/lib64/gstreamer-1.0/libgstrav1e.so
	/usr/lib64/gstreamer-1.0/libgstrsvideofx.so
	/usr/lib64/gstreamer-1.0/libgstgopbuffer.so
	/usr/lib64/gstreamer-1.0/libgstquinn.so
	/usr/lib64/gstreamer-1.0/libgstskia.so
	/usr/lib64/gstreamer-1.0/libgstvvdec.so
	/usr/lib64/gstreamer-1.0/libgstrswebp.so
	/usr/lib64/gstreamer-1.0/libgstwhisper.so
"

src_prepare() {
	default

	ln -s "${WORKDIR}/vendor" "${S}/" || die
	sed -i "${ECARGO_HOME}/config.toml" \
		-e '/source.crates-io/d' \
		-e '/replace-with = "gentoo"/d' \
		-e '/local-registry = "\/nonexistent"/d'  || die

	cat "${WORKDIR}"/vendor/vendor-config.toml >> "${ECARGO_HOME}/config.toml" || die

	python_fix_shebang .
}

src_configure() {
	export SKIA_BINARIES_URL="file://${DISTDIR}/${SKIA_BIN}.tar.gz"
	local emesonargs=(
		$(meson_feature audiofx)
		$(meson_feature analytics)
		$(meson_feature cdg)
		$(meson_feature claxon)
		$(meson_feature csound)
		$(meson_feature elevenlabs)
		$(meson_feature gif)
		$(meson_feature gtk4)
		$(meson_feature hsv)
		$(meson_feature lewton)
		$(meson_feature ffv1)
		$(meson_feature skia)
		$(meson_feature speechmatics)
		$(meson_feature spotify)
		$(meson_feature videofx)
		$(meson_feature webp)
		$(meson_feature test tests '')
	)

	meson_src_configure
}

src_install() {
	meson_src_install
}
