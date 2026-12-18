# Copyright 2024-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Chat client for https://twitch.tv"
HOMEPAGE="https://chatterino.com/"

CERTIFY_COMMIT="a448a3915ddac716ce76e4b8cbf0e7f4153ed1e2"
DATE_COMMIT="179a6b921ccd6179b5b04dce812a89f71a51b4df"
EXPECTED_COMMIT="622f7c263958f92ee33428599317b061dde278c3"
FMT_COMMIT="123913715afeb8a437e6388b4473fcc4753e1c9a"
LIBCOMMUNI_COMMIT="9dc0de7c91d362abc431f680dd94e81eadf41622"
LUA_COMMIT="1ab3208a1fceb12fca8f24ba57d6e13c5bff15e3"
SOL2_COMMIT="2b0d2fe8ba0074e16b499940c4f3126b9c7d3471"

SRC_URI="
	https://github.com/Chatterino/certify/archive/${CERTIFY_COMMIT}.tar.gz
		-> ${PN}-certify-${CERTIFY_COMMIT}.tar.gz
	https://github.com/HowardHinnant/date/archive/${DATE_COMMIT}.tar.gz
		-> ${PN}-date-${DATE_COMMIT}.tar.gz
	https://github.com/nonstd-lite/expected-lite/archive/${EXPECTED_COMMIT}.tar.gz
		-> ${PN}-expected-${EXPECTED_COMMIT}.tar.gz
	https://github.com/fmtlib/fmt/archive/${FMT_COMMIT}.tar.gz
		-> ${PN}-fmt-${FMT_COMMIT}.tar.gz
	https://github.com/Chatterino/libcommuni/archive/${LIBCOMMUNI_COMMIT}.tar.gz
		-> ${PN}-libcommuni-${LIBCOMMUNI_COMMIT}.tar.gz
	https://github.com/lua/lua/archive/${LUA_COMMIT}.tar.gz
		-> ${PN}-lua-${LUA_COMMIT}.tar.gz
	https://github.com/ThePhD/sol2/archive/${SOL2_COMMIT}.tar.gz
		-> ${PN}-sol2-${SOL2_COMMIT}.tar.gz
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

RESTRICT="mirror"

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
	dev-cpp/magic_enum
	>=dev-cpp/pajlada-serialize-0.3.0
	>=dev-cpp/pajlada-signals-0.1.3
	dev-libs/miniaudio
	dev-libs/boost:=
	dev-libs/rapidjson
"
BDEPEND="dev-qt/qttools:6[linguist]"

PATCHES=(
	"${FILESDIR}/${P}-find-system-packages.patch"
)

pkg_pretend() {
	if ! test-flag-CXX -std=c++23; then
		eerror "${P} requires C++23-capable C++ compiler. Your current compiler"
		eerror "does not seem to support -std=c++23 option. Please upgrade your compiler"
		eerror "to gcc-13 or an equivalent version supporting C++23."
		die "Currently active compiler does not support -std=c++23"
	fi
}

if [[ "${PV}" == "9999" ]]; then
src_unpack() {
	local pkg
	local -a pkgs=(
		certify-${CERTIFY_COMMIT}
		date-${DATE_COMMIT}
		expected-${EXPECTED_COMMIT}
		fmt-${FMT_COMMIT}
		libcommuni-${LIBCOMMUNI_COMMIT}
		lua-${LUA_COMMIT}
		sol2-${SOL2_COMMIT}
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
		expected-lite
		libcommuni
		sol2
	)

	for lib in "${libs[@]}"; do
		rmdir lib/"${lib}" || die "can't remove stubbed libdir: ${lib}"
		ln -sr ../"${lib}"-* ./lib/"${lib}" || die "failed to create symlink for ${lib}"
	done

	# bundled sublibs for twitch-eventsub-ws lib
	libs=(
		date
		fmt
	)

	for lib in "${libs[@]}"; do
		sublib=lib/twitch-eventsub-ws/lib/"${lib}"
		rmdir "${sublib}" || die "can't remove stubbed libdir: ${lib}"
		ln -sr ../"${lib}"-* ./"${sublib}" || die "failed to create symlink for ${lib}"
	done
	# --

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
		-DBUILD_WITH_QT6=ON
		-DBUILD_WITH_LIBNOTIFY=$(usex libnotify)
		-DCHATTERINO_PLUGINS=$(usex plugins)
		-DCHATTERINO_SPELLCHECK=$(usex spell)
		-DCHATTERINO_UPDATER=OFF
		-DUSE_SYSTEM_MINIAUDIO=ON
	)

	append-cppflags -I/usr/include/miniaudio
	use debug || append-cxxflags -DNDEBUG

	cmake_src_configure
}

pkg_postinst() {
	xdg_pkg_postinst
	optfeature "for opening streams in a local video player" net-misc/streamlink
}
