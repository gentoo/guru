# Copyright 2022-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit shell-completion

MY_PN="${PN/-bin/}"

DESCRIPTION="Run gitlab pipelines locally as shell executor or docker executor"
HOMEPAGE="https://github.com/firecow/gitlab-ci-local"
SRC_URI="https://github.com/firecow/gitlab-ci-local/releases/download/${PV}/${MY_PN}-linux-amd64.tar.gz -> ${P}-amd64.tar.gz"

S="${WORKDIR}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

# gitlab-ci-local requires debug information to run, as it performs a
# sort of self-introspection.
RESTRICT="strip"

QA_PREBUILT="usr/bin/${MY_PN}"

src_compile() {
	# Generate zsh completion.
	./${MY_PN} --completion > _${MY_PN} || die
}

src_install() {
	dobin ${MY_PN}

	dozshcomp _${MY_PN}
}
