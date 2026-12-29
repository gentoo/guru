# Copyright 2022-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit go-module shell-completion

DESCRIPTION="Render markdown on the CLI, with pizzazz!"
HOMEPAGE="https://github.com/charmbracelet/glow"
SRC_URI="https://github.com/charmbracelet/glow/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	https://github.com/gentoo-golang-dist/${PN}/releases/download/v${PV}/${P}-deps.tar.xz
"

LICENSE="MIT"
#gentoo-go-license glow-3.1.1.ebuild
LICENSE+=" Apache-2.0 BSD MIT OFL-1.1 "
SLOT="0"
KEYWORDS="~amd64"

BDEPEND=">=dev-lang/go-1.27.5"

src_compile(){
	ego build -v -o bin/glow
}

src_test(){
	ego test -v ./...
}

src_install() {
	dobin bin/glow

	# Run without a controlling terminal: glow probes /dev/tty for
	# colors/cursor position on startup, which garbles the build output.
	local glow=( setsid -w bin/glow )

	"${glow[@]}" man > glow.1 || die "generating man page failed"
	doman glow.1
	einstalldocs

	"${glow[@]}" completion bash > "${PN}" || die "generating bash completion failed"
	dobashcomp "${PN}"

	"${glow[@]}" completion zsh > "_${PN}" || die "generating zsh completion failed"
	dozshcomp "_${PN}"

	"${glow[@]}" completion fish > "${PN}.fish" || die "generating fish completion failed"
	dofishcomp "${PN}.fish"
}
