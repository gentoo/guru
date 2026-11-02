
# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{14..15} )
WX_GTK_VER="3.2-gtk3"
MY_PN="preFlight"

inherit cmake wxwidgets udev xdg python-single-r1

DESCRIPTION="An advanced mesh slicer for generating G-code for fused-filament-fabrication"
HOMEPAGE="https://github.com/oozebot/preFlight"

SRC_URI="https://github.com/oozebot/preFlight/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${MY_PN}-${PV}"

LICENSE="AGPL-3"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+gui python pch"

# STEP and test support are not exposed as USE flags until their respective
# build requirements are available and functional.
REQUIRED_USE="
	python? ( ${PYTHON_REQUIRED_USE} )
"

PATCHES=(
	"${FILESDIR}/preflight-1.4.1-eigen-expression.patch"
	"${FILESDIR}/preflight-1.4.1-eigen-support-spots.patch"
	"${FILESDIR}/preflight-1.4.1-python-disabled-timeout.patch"
	"${FILESDIR}/preflight-1.4.1-serial-unistd.patch"
	"${FILESDIR}/preflight-1.4.1-redrawlock-type-traits.patch"
	"${FILESDIR}/preflight-1.4.1-export-script-python-guard.patch"
)

BDEPEND="
	virtual/pkgconfig
	python? (
		${PYTHON_DEPS}
	)
"

CDEPEND="
	>=dev-libs/boost-1.83.0:=[nls]
	media-libs/qhull:=
	dev-cpp/tbb:=
	net-misc/curl
	virtual/zlib:=
	dev-libs/expat
	media-libs/libpng:0=
	media-libs/libjpeg-turbo:=
	virtual/opengl
	>=sci-libs/nlopt-1.4
	sci-mathematics/z3:=
	sys-apps/dbus
	gui? (
		x11-libs/wxGTK:${WX_GTK_VER}=[opengl]
	)
	python? (
		${PYTHON_DEPS}
	)
"

RDEPEND="${CDEPEND}
	virtual/udev
"

DEPEND="${CDEPEND}
	>=dev-cpp/eigen-3.3.7
	media-libs/nanosvg
	dev-cpp/nlohmann_json
	dev-libs/cereal
	dev-libs/heatshrink
	sci-mathematics/cgal
	media-libs/qhull[static-libs]
	python? (
		$(python_gen_cond_dep '
			dev-python/pybind11[${PYTHON_USEDEP}]
		')
	)
"

pkg_setup() {
	if use python; then
		python-single-r1_pkg_setup
	fi
}

src_configure() {
	CMAKE_BUILD_TYPE="Release"

	local mycmakeargs=(
		-DPREFLIGHT_GTK=3
		-DPREFLIGHT_GUI=$(usex gui ON OFF)
		-DPREFLIGHT_PYTHON_PREPROCESSOR=$(usex python ON OFF)
		# As of 2026-10-22: There is no correct occt version in the gentoo tree
		#-DPREFLIGHT_ENABLE_FORMAT_STEP="$(usex step ON OFF)"
		-DPREFLIGHT_ENABLE_FORMAT_STEP=OFF
		-DPREFLIGHT_PCH=$(usex pch ON OFF)
		# As of 2026-10-22: The test directory is still missing
		#-DPREFLIGHT_BUILD_TESTS="$(usex test ON OFF)"
		-DPREFLIGHT_FHS=ON
		-DPREFLIGHT_DESKTOP_INTEGRATION=OFF
	)

	if use gui; then
		setup-wxwidgets
	fi

	cmake_src_configure
}

pkg_postinst() {
	xdg_pkg_postinst
	udev_reload
}

pkg_postrm() {
	xdg_pkg_postrm
	udev_reload
}
