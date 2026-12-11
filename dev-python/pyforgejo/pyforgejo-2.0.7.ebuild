# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=poetry
PYTHON_COMPAT=( python3_{12..14} )

inherit distutils-r1

DESCRIPTION="Client library for accessing the Forgejo API"
HOMEPAGE="
	https://pypi.org/project/pyforgejo/
	https://codeberg.org/harabat/pyforgejo
"
SRC_URI="https://codeberg.org/harabat/${PN}/archive/${PV}.tar.gz -> ${P}.vcs.tar.gz"
S="${WORKDIR}/${PN}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

# Tests need a running Forgejo server.
RESTRICT="test"

RDEPEND="
	>=dev-python/httpx-0.28.1[${PYTHON_USEDEP}]
	>=dev-python/pydantic-2.11.2[${PYTHON_USEDEP}]
	>=dev-python/python-dotenv-1.1.0[${PYTHON_USEDEP}]
"

EPYTEST_PLUGINS=()
distutils_enable_tests pytest
