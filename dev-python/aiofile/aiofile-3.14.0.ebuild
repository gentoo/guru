# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYTHON_COMPAT=( python3_{13..15} )

inherit distutils-r1

DESCRIPTION="Asynchronous file operations"
HOMEPAGE="
	https://github.com/mosquito/aiofile
	https://pypi.org/project/aiofile/
"
SRC_URI="https://github.com/mosquito/${PN}/archive/${PV}.tar.gz -> ${P}.gh.tar.gz"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64" # TODO ~arm64; depends on caio-1.0.0

RDEPEND="
	~dev-python/caio-1.0.0[${PYTHON_USEDEP}]
"

EPYTEST_PLUGINS=( aiomisc-pytest )
distutils_enable_tests pytest
