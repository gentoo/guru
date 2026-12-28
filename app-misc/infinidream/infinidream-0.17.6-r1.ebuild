# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake desktop

IMGUI_COMMIT="6ded5230d043aa32c755e65c910c2af5002fb9f9"
DESCRIPTION="Realize the collective dream of sleeping computers from all over the internet"
HOMEPAGE="https://infinidream.ai"
SRC_URI="
	https://github.com/e-dream-ai/client/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz
	https://github.com/ocornut/imgui/archive/${IMGUI_COMMIT}.tar.gz -> imgui-${IMGUI_COMMIT}.tar.gz
"

S="${WORKDIR}/client-${PV}/client_generic/LinuxBuild"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64"
IUSE="gnome wayland X"

REQUIRED_USE="
	gnome? ( wayland )
	|| ( X wayland )
"

DEPEND="
	dev-libs/boost:=
	dev-libs/openssl:=
	media-libs/libpng:=
	media-libs/vulkan-loader
	media-video/ffmpeg:=
	net-misc/curl
	X? (
		x11-libs/libX11
		x11-libs/libXrender
	)
	wayland? (
		dev-libs/wayland
		x11-libs/libxkbcommon
		gnome? ( gui-libs/libdecor )
	)
"

BDEPEND="
	dev-build/cmake
	virtual/pkgconfig
	dev-util/vulkan-headers
	media-libs/shaderc
	wayland? (
		dev-libs/wayland-protocols
		dev-util/wayland-scanner
	)
"

RDEPEND="${DEPEND}"

src_unpack() {
	default
	rm -rf "${WORKDIR}/client-${PV}/client_generic/imgui" || die
	mv "${WORKDIR}/imgui-${IMGUI_COMMIT}" "${WORKDIR}/client-${PV}/client_generic/imgui" || die
}

src_prepare() {
	pushd "${WORKDIR}/client-${PV}" >/dev/null || die
	eapply -p1 "${FILESDIR}/${P}-r1-add-build-options-and-install-rules.patch"
	popd >/dev/null || die
	cmake_src_prepare
}

src_configure() {
	local mycmakeargs=(
		-DENABLE_X11=$(usex X ON OFF)
		-DENABLE_WAYLAND=$(usex wayland ON OFF)
		-DENABLE_LIBDECOR=$(usex gnome ON OFF)
	)
	cmake_src_configure
}

src_install() {
	local appdir=/usr/libexec/infinidream

	insinto "${appdir}"
	doins "${BUILD_DIR}"/BuildData.json
	doins "${S}"/../Runtime/*

	insinto "${appdir}/shaders"
	doins "${BUILD_DIR}"/shaders/*.spv

	exeinto "${appdir}"
	doexe "${BUILD_DIR}/infinidream"

	newbin - infinidream <<-EOF
		#!/bin/sh
		cd "${EPREFIX}${appdir}" && exec ./infinidream "\$@"
		EOF

	domenu "${S}/infinidream.desktop"
	newicon "${S}/../Runtime/logo.png" infinidream.png
}
