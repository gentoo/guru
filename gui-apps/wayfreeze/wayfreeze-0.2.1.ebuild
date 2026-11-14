# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	aho-corasick@1.1.5
	anstream@1.0.0
	anstyle-parse@1.0.0
	anstyle-query@1.1.5
	anstyle-wincon@3.0.11
	anstyle@1.0.14
	argparse@0.2.2
	bitflags@1.3.2
	bitflags@2.13.1
	cc@1.4.4
	cfg-if@1.0.4
	clap@4.6.6
	clap_builder@4.6.6
	clap_derive@4.6.4
	clap_lex@1.1.0
	colorchoice@1.0.5
	defmt-macros@1.1.1
	defmt-parser@1.0.0
	defmt@1.1.1
	downcast-rs@1.2.1
	env_filter@2.0.0
	env_logger@0.11.11
	errno@0.3.14
	fastrand@2.5.0
	find-msvc-tools@0.1.11
	getrandom@0.4.3
	heck@0.5.0
	is_terminal_polyfill@1.70.2
	jiff-core@0.1.0
	jiff-static@0.2.35
	jiff@0.2.35
	libc@0.2.189
	linux-raw-sys@0.12.1
	log@0.4.34
	memchr@2.8.3
	memmap2@0.8.0
	once_cell@1.21.4
	once_cell_polyfill@1.70.2
	pkg-config@0.3.34
	portable-atomic-util@0.2.7
	portable-atomic@1.15.0
	proc-macro2@1.0.107
	quick-xml@0.41.0
	quote@1.0.47
	r-efi@6.0.0
	regex-automata@0.4.18
	regex-syntax@0.8.11
	regex@1.13.1
	rustix@1.1.4
	serde_core@1.0.229
	serde_derive@1.0.229
	shlex@2.0.1
	smallvec@1.15.2
	strsim@0.11.1
	syn@2.0.119
	syn@3.0.3
	tempfile@3.27.0
	thiserror-impl@2.0.20
	thiserror@2.0.20
	unicode-ident@1.0.24
	utf8parse@0.2.2
	wayland-backend@0.3.17
	wayland-client@0.31.15
	wayland-protocols-wlr@0.2.0
	wayland-protocols@0.31.2
	wayland-scanner@0.31.11
	wayland-server@0.31.14
	wayland-sys@0.31.11
	windows-link@0.2.1
	windows-sys@0.61.2
	xkbcommon@0.7.0
	xkeysym@0.2.1
"

inherit cargo

DESCRIPTION="Tool to freeze the screen of a Wayland compositor "
HOMEPAGE="https://github.com/Jappie3/wayfreeze"

if [[ ${PV} == 9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/Jappie3/wayfreeze.git"
else
	SRC_URI="
		https://github.com/Jappie3/wayfreeze/archive/refs/tags/${PV}.tar.gz -> ${P}.gh.tar.gz
		${CARGO_CRATE_URIS}
	"
	KEYWORDS="~amd64"
fi

LICENSE="AGPL-3"
# Dependent crate licenses
LICENSE+=" MIT Unicode-3.0"
SLOT="0"

DEPEND="x11-libs/libxkbcommon"
RDEPEND="${DEPEND}"

src_unpack() {
	if [[ ${PV} == 9999 ]] ; then
		git-r3_src_unpack
		pushd "${S}" || die
		cargo_live_src_unpack
		popd
	else
		cargo_src_unpack
	fi
}

src_install() {
	cargo_src_install
	einstalldocs
}
