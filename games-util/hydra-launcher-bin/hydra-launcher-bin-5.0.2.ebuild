# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop unpacker xdg

MY_COMMIT="0439e44"

DESCRIPTION="Open-source gaming platform and launcher (native Hydra Neo build)"
HOMEPAGE="https://hydralauncher.gg/ https://github.com/hydralauncher/hydra"
SRC_URI="https://github.com/hydralauncher/hydra/releases/download/v${PV}/Hydra-Neo-${PV}-${MY_COMMIT}-amd64.deb -> ${P}.deb"
S="${WORKDIR}"

LICENSE="Apache-2.0 Commons-Clause-1.0 BSD BSD-2 Boost-1.0 GPL-3 GPL-3+ ISC LGPL-2.1+ MIT MPL-2.0 OFL-1.1 Unicode-3.0 unRAR ZLIB"
SLOT="0"
KEYWORDS="-* ~amd64"
RESTRICT="bindist mirror strip"
QA_PREBUILT="opt/hydra-neo/*"

RDEPEND="
	dev-libs/glib:2
	dev-libs/openssl:=
	media-libs/alsa-lib
	media-libs/dav1d:=
	media-libs/fontconfig
	media-libs/libva:=
	media-libs/mesa
	media-libs/vulkan-loader
	media-video/pipewire:=
	net-libs/libsoup:3.0
	net-libs/webkit-gtk:4.1
	virtual/libudev:=
	virtual/zlib:=
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3
	x11-libs/libX11
	x11-libs/libvdpau
	x11-libs/libxcb:=
	x11-libs/libxkbcommon[X]
	x11-misc/xdg-utils
"

src_install() {
	dodir /opt
	cp -a opt/hydra-neo "${ED}/opt/" || die

	dosym ../../opt/hydra-neo/hydra /usr/bin/hydra-neo

	domenu usr/share/applications/hydra-neo.desktop
	doicon -s 256 usr/share/icons/hicolor/256x256/apps/hydra-neo.png
}
