# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..14} )
inherit distutils-r1

COMMIT="2d6823e0a869a165a32d19b345d8f0e0243e4f4a"
DESCRIPTION="Reusable client middlewares for aiohttp"
HOMEPAGE="
	https://pypi.org/project/aiohttp-client-middlewares/
	https://github.com/aio-libs/aiohttp-client-middlewares
"
SRC_URI="https://github.com/aio-libs/${PN}/archive/${COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${PN}-${COMMIT}"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	>=dev-python/aiohttp-3.12[${PYTHON_USEDEP}]
	>=dev-python/yarl-1.17.0[${PYTHON_USEDEP}]
"

EPYTEST_PLUGINS=( pytest-aiohttp pytest-asyncio )
distutils_enable_tests pytest
