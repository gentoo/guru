# Copyright 2020-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.91.0"

inherit cargo cmake optfeature

DESCRIPTION="Feature-rich and resource-friendly replacement for i3status, written in Rust"
HOMEPAGE="https://github.com/greshake/i3status-rust/"
SRC_URI="
	https://github.com/greshake/i3status-rust/archive/refs/tags/v${PV}.tar.gz -> ${P}.gh.tar.gz
	https://github.com/greshake/i3status-rust/releases/download/v${PV}/i3status-rs.1 -> ${P}-man.1
	https://github.com/gentoo-crate-dist/i3status-rust/releases/download/v0.40.0/${PN}-0.40.0-crates.tar.xz
"

BORING_SYS_S="${ECARGO_VENDOR}/boring-sys-5.2.0"
CMAKE_USE_DIR="${BORING_SYS_S}/deps/boringssl"

LICENSE="GPL-3"
# Dependent crate licenses
LICENSE+="
	0BSD Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD CC0-1.0
	CDLA-Permissive-2.0 GPL-3+ ISC MIT MPL-2.0 MirOS Unicode-3.0
	Unicode-DFS-2016
"
SLOT="0"
KEYWORDS="~amd64"

IUSE="notmuch pipewire pulseaudio speedtest test"
REQUIRED_USE="test? ( notmuch speedtest )"
RESTRICT="!test? ( test )"

DEPEND="
	sys-apps/lm-sensors:=
	notmuch? ( net-mail/notmuch:= )
	pulseaudio? ( media-libs/libpulse )
	pipewire? ( >=media-video/pipewire-0.3:= )
"
RDEPEND="${DEPEND}"
BDEPEND="
	virtual/pkgconfig
	pipewire? ( llvm-core/clang )
	speedtest? ( llvm-core/clang )
	test? ( x11-libs/pango )
"

PATCHES=( "${FILESDIR}"/${PN}-0.35.0-gitless.patch )

QA_FLAGS_IGNORED="usr/bin/i3status-rs"

src_prepare() {
	pushd "${BORING_SYS_S}" >/dev/null || die
	eapply "${FILESDIR}"/boring-sys-5.2.0-patch-without-git.patch
	popd >/dev/null || die

	if use speedtest; then
		# triggers bug #964405 warning, but never gets used
		rm "${CMAKE_USE_DIR}"/util/ar/testdata/sample/CMakeLists.txt || die
		cmake_src_prepare
	else
		default
	fi

	local COMMIT="adb559704d21a889806b85e1020d808da8ed3594"
	local DATE="2026-11-08"
	sed -e "s/%COMMIT%/${COMMIT:0:9}/" -e "s/%DATE%/${DATE}/" \
		-i build.rs || die
	sed "s/(commit[^)]*)/(${COMMIT:0:9} ${DATE})/g" \
		"${DISTDIR}"/${P}-man.1 > "${WORKDIR}"/i3status-rs.1 || die
}

src_configure() {
	local myfeatures=(
		$(usev debug debug_borders)
		$(usev notmuch)
		$(usev pipewire)
		$(usev speedtest)
		icu_calendar
		maildir
	)
	cargo_src_configure $(usev !pulseaudio '--no-default-features')

	if use speedtest; then
		local mycmakeargs=(
			# Statically link the bundled boringssl
			-DBUILD_SHARED_LIBS=OFF \
			-DBUILD_TESTING=OFF
		)
		cmake_src_configure
	fi
}

src_compile() {
	cargo_src_compile
}

src_test() {
	cargo_src_test
}

src_install() {
	cargo_src_install
	doman "${WORKDIR}"/i3status-rs.1
	insinto /usr/share/i3status-rust
	doins -r files/icons files/themes
	dodoc NEWS.md CONTRIBUTING.md
	docinto examples
	dodoc examples/*.toml
}

pkg_postinst() {
	optfeature_header "Configurable fonts for themes and icons:"
	optfeature "themes using the Powerline arrow char" media-fonts/powerline-symbols
	optfeature "the awesome icon set" media-fonts/fontawesome
	optfeature_header "Status bar blocks with additional requirements:"
	optfeature "ALSA volume support" media-sound/alsa-utils
	optfeature "advanced/non-standard battery support" sys-power/apcupsd sys-power/upower
	optfeature "bluetooth support" net-wireless/bluez
	optfeature "KDE Connect support" kde-misc/kdeconnect
	optfeature "Taskwarrior support" app-misc/task
	optfeature "VPN support" net-vpn/mullvadvpn-app
	elog "The music block supports all music players that implement the MPRIS"
	elog "interface. These include media-sound/rhythmbox, media-sound/mpv and"
	elog "www-client/firefox among others. MPRIS support may be built-in or"
	elog "require additional plugins."
}
