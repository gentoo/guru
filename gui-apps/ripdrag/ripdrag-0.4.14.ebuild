# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES=""

RUST_MIN_VER="1.85.0"

inherit cargo

DESCRIPTION="Drag and Drop files to and from the terminal"
HOMEPAGE="https://github.com/nik012003/ripdrag"
SRC_URI="
	https://github.com/nik012003/ripdrag/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	https://github.com/dilluti0n/gentoo-distfiles/releases/download/${P}/${P}-crates.tar.xz
"

LICENSE="GPL-3"
# Dependent crate licenses
LICENSE+=" Apache-2.0-with-LLVM-exceptions MIT Unicode-3.0"
SLOT="0"
KEYWORDS="~amd64"

DEPEND="
	dev-libs/glib:2
	>=gui-libs/gtk-4.8:4
	media-libs/graphene
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/pango
"
RDEPEND="${DEPEND}"
BDEPEND="virtual/pkgconfig"

QA_FLAGS_IGNORED="usr/bin/ripdrag"

src_prepare() {
	default
	sed -i '/^strip = true/d' Cargo.toml || die
}

src_install() {
	cargo_src_install
	einstalldocs
}
