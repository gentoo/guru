# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.88.0"

inherit cargo gnome2-utils meson xdg

DESCRIPTION="Korean IME (Rust engine with GTK/Qt/XIM/Wayland frontends)"
HOMEPAGE="https://github.com/Riey/kime"
SRC_URI="
	https://github.com/Riey/kime/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	https://github.com/dilluti0n/gentoo-distfiles/releases/download/${P}/${P}-crates.tar.xz
"

LICENSE="GPL-3+"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 BSD Boost-1.0 CC0-1.0 ISC MIT MPL-2.0 OFL-1.1
	UbuntuFontLicense-1.0 Unicode-3.0 Unlicense ZLIB
"
SLOT="0"
KEYWORDS="~amd64"
IUSE="X +candidate-window debug +gtk3 +gtk4 qt6 wayland"
REQUIRED_USE="|| ( X wayland )"

DEPEND="
	gtk3? ( x11-libs/gtk+:3 )
	gtk4? ( gui-libs/gtk:4 )
	qt6? ( dev-qt/qtbase:6=[gui] )
	wayland? ( x11-libs/libxkbcommon )
"
RDEPEND="
	${DEPEND}
	sys-apps/dbus
	candidate-window? (
		media-libs/libglvnd
		x11-libs/libxkbcommon
		wayland? ( dev-libs/wayland )
		X? (
			x11-libs/libxkbcommon[X]
			x11-libs/libX11
			x11-libs/libXcursor
			x11-libs/libXi
			x11-libs/libXrandr
		)
	)
"
BDEPEND="
	virtual/pkgconfig
"

# v3.2.0's meson.build runs cargo from the build dir without --manifest-path
# and expects artifacts in ${S}/target, so build inside the source tree.
BUILD_DIR="${S}/build"

# Built by cargo as a cdylib, upstream does not set a SONAME
QA_SONAME="usr/lib.*/libkime_engine.so"

src_configure() {
	local emesonargs=(
		-Dcargo_profile=$(usex debug debug release)
		-Dsystem_engine=false
		-Dinstall_headers=true
		-Dinstall_docs=false
		-Dcheck=enabled
		$(meson_feature gtk3)
		$(meson_feature gtk4)
		-Dqt5=disabled
		$(meson_feature qt6)
		$(meson_feature X xim)
		$(meson_feature wayland)
		-Dindicator=enabled
		$(meson_feature candidate-window candidate_window)
		-Dqt6_plugindir="${EPREFIX}/usr/$(get_libdir)/qt6/plugins"
	)
	meson_src_configure
}

src_compile() {
	cargo_env meson_src_compile
}

src_test() {
	cargo_src_test --workspace
}

src_install() {
	meson_src_install
	dodoc README.md README.ko.md NOTICE.md docs/CHANGELOG.md res/default_config.yaml
	docompress -x /usr/share/doc/${PF}/default_config.yaml
}

pkg_postinst() {
	xdg_pkg_postinst
	use gtk3 && gnome2_query_immodules_gtk3

	elog "To use kime, set the following environment variables"
	elog "(e.g. in ~/.xprofile or /etc/environment):"
	elog "  GTK_IM_MODULE=kime"
	elog "  QT_IM_MODULE=kime"
	elog "  XMODIFIERS=@im=kime"
	elog
	elog "The default configuration is installed at"
	elog "  ${EPREFIX}/usr/share/doc/${PF}/default_config.yaml"
	elog "Copy it to ~/.config/kime/config.yaml to customize."
}

pkg_postrm() {
	xdg_pkg_postrm
	use gtk3 && gnome2_query_immodules_gtk3
}
