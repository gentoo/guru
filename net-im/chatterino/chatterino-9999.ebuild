# Copyright 2024-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Chat client for https://twitch.tv"
HOMEPAGE="https://chatterino.com/"

CERTIFY_COMMIT="a448a3915ddac716ce76e4b8cbf0e7f4153ed1e2"
LIBCOMMUNI_COMMIT="9dc0de7c91d362abc431f680dd94e81eadf41622"
LUA_COMMIT="1ab3208a1fceb12fca8f24ba57d6e13c5bff15e3"

SRC_URI="
	https://github.com/Chatterino/certify/archive/${CERTIFY_COMMIT}.tar.gz
		-> ${PN}-certify-${CERTIFY_COMMIT}.tar.gz
	https://github.com/Chatterino/libcommuni/archive/${LIBCOMMUNI_COMMIT}.tar.gz
		-> ${PN}-libcommuni-${LIBCOMMUNI_COMMIT}.tar.gz
	https://github.com/lua/lua/archive/${LUA_COMMIT}.tar.gz
		-> ${PN}-lua-${LUA_COMMIT}.tar.gz
"

if [[ "${PV}" == "9999" ]]; then
	EGIT_REPO_URI="https://github.com/Chatterino/chatterino2.git/"
	EGIT_BRANCH="master"
	EGIT_SUBMODULES=() # disable submodules

	inherit git-r3
else
	SRC_URI+="https://github.com/Chatterino/chatterino2/archive/v${PV}.tar.gz -> ${P}.tar.gz"
	S="${WORKDIR}/chatterino2-${PV}"

	KEYWORDS="~amd64"
fi

inherit cmake flag-o-matic optfeature xdg

LICENSE="MIT"
# bundled dependencies
LICENSE+=" Boost-1.0 MIT Unlicense"
SLOT="0"
IUSE="debug libnotify +plugins spell"

# restrict test for now. I'm looking to add test support, but running them requires
# to package two differents local servers. Moreover the main problem is that
# building tests fails without >=dev-cpp/magic_enum-0.10.0 (currently not in portage)
RESTRICT="mirror test"

RDEPEND="
	dev-libs/openssl:=
	>=dev-cpp/pajlada-settings-0.5.1_pre
	dev-qt/qtbase:6[concurrent,gui,network,widgets]
	dev-qt/qtsvg:6
	dev-qt/qtimageformats:6
	libnotify? (
		dev-libs/glib:2
		x11-libs/gdk-pixbuf:2
		x11-libs/libnotify
	)
	spell? ( app-text/hunspell )
"
DEPEND="
	${RDEPEND}
	dev-cpp/expected-lite
	dev-cpp/magic_enum
	>=dev-cpp/pajlada-serialize-0.3.0
	>=dev-cpp/pajlada-signals-0.1.3
	dev-cpp/sol2
	dev-libs/miniaudio
	dev-libs/boost:=
	dev-libs/rapidjson
"
BDEPEND="dev-qt/qttools:6[linguist]"

PATCHES=(
	"${FILESDIR}/${P}-find-system-packages.patch"
)

pkg_pretend() {
	if [[ ${MERGE_TYPE} != binary ]]; then
		if ! test-flag-CXX -std=c++23; then
			eerror "${P} requires C++23-capable C++ compiler. Your current compiler"
			eerror "does not seem to support -std=c++23 option. Please upgrade your compiler"
			eerror "to gcc-13 or an equivalent version supporting C++23."
			die "Currently active compiler does not support -std=c++23"
		fi
	fi
}

if [[ "${PV}" == "9999" ]]; then
src_unpack() {
	local pkg
	local -a pkgs=(
		certify-${CERTIFY_COMMIT}
		libcommuni-${LIBCOMMUNI_COMMIT}
		lua-${LUA_COMMIT}
	)

	for pkg in "${pkgs[@]}"; do
		unpack ${PN}-${pkg}.tar.gz
	done

	git-r3_src_unpack
}
fi

src_prepare() {
	local lib sublib
	local -a libs=(
		certify
		libcommuni
	)

	for lib in "${libs[@]}"; do
		rmdir lib/"${lib}" || die "can't remove stubbed libdir: ${lib}"
		ln -sr ../"${lib}"-* ./lib/"${lib}" || die "failed to create symlink for ${lib}"
	done

	# bundled lua -- see chatterino2/pull/6495
	rmdir lib/lua/src || die
	ln -sr ../lua-* lib/lua/src || die

	# delete ccache detection - already handled by portage
	sed -i -e '/CCACHE_PROGRAM ccache/,+6d' CMakeLists.txt || die "Sed ccache broke !"

	# disable doxygen automagic detection
	# doyxgen doc generation seems anyway broken for now
	sed -i -e '/find_package(Doxygen)/d' CMakeLists.txt || die "Sed doxygen broke !"

	# bug 936966
	sed 's/-Werror[^[:space:])"]*//' -i src/CMakeLists.txt || die "Sed Werror broke !"

	cmake_src_prepare
}

src_configure() {
	local CMAKE_BUILD_TYPE=$(usex debug Debug Release)

	local mycmakeargs=(
		-DBoost_USE_STATIC_LIBS=OFF
		-DBUILD_TESTS=OFF
		-DBUILD_WITH_QT6=ON
		-DBUILD_WITH_LIBNOTIFY=$(usex libnotify)
		-DCHATTERINO_PLUGINS=$(usex plugins)
		-DCHATTERINO_SPELLCHECK=$(usex spell)
		-DCHATTERINO_UPDATER=OFF
		-DUSE_SYSTEM_MINIAUDIO=ON
	)

	append-cppflags -I"${ESYSROOT}"/usr/include/miniaudio
	use debug || append-cxxflags -DNDEBUG

	cmake_src_configure
}

pkg_postinst() {
	xdg_pkg_postinst
	optfeature "for opening streams in a local video player" net-misc/streamlink
}
