# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.94.0"

inherit cargo shell-completion

DESCRIPTION="A Command Line Utility for exporting data from Ente"
HOMEPAGE="https://ente.com"
SRC_URI="https://github.com/ente/ente/archive/refs/tags/${PN}-v${PV}.tar.gz -> ${P}.tar.gz"
DEPS_URI="https://github.com/gentoo-crate-dist/ente/releases/download/${PN}-v${PV}/${PN}-v${PV}-crates.tar.xz"
SRC_URI+=" ${DEPS_URI}"

S=${WORKDIR}/ente-${PN}-v${PV}

LICENSE="AGPL-3"
# Dependent crate licenses
LICENSE+="
	0BSD Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD-2 BSD CC0-1.0
	CDLA-Permissive-2.0 ISC MIT MPL-2.0 UoI-NCSA POSTGRESQL Unicode-3.0
	ZLIB
"
SLOT="0"
KEYWORDS="~amd64"

DEPEND="
	dev-db/sqlcipher:=
	sys-apps/dbus
"
RDEPEND="${DEPEND}"
BDEPEND="virtual/pkgconfig"

# We only need the ente-cli app
PATCHES=( "${FILESDIR}/${PN}-prune-workspace.patch" )

src_compile() {
	# Dynamic linking results in errors during linking
	export LIBSQLITE3_SYS_USE_PKG_CONFIG=1
	export SQLCIPHER_STATIC=0
	export PKG_CONFIG_ALLOW_CROSS=1

	pushd "rust" || die
	# File contains other stuff that is not needed
	rm "Cargo.lock" || die
	cargo_src_compile --package ${PN}
}

src_install() {
	cargo_src_install --path "rust/apps/cli"

	BIN_NAME="ente"
	BIN="rust/$(cargo_target_dir)/${BIN_NAME}"
	mkdir completions || die
	for shell in bash fish zsh; do
		"${BIN}" completion ${shell} > "completions/${BIN_NAME}.${shell}" || die
	done

	newbashcomp "completions/${BIN_NAME}.bash" "${BIN_NAME}"
	dofishcomp "completions/${BIN_NAME}.fish"
	newzshcomp "completions/${BIN_NAME}.zsh" "_${BIN_NAME}"
}

src_test() {
	cd "rust" || die
	default
}
