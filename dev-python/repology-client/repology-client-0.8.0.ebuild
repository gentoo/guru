# Copyright 2024-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{13..14} )
DISTUTILS_USE_PEP517=hatchling
inherit distutils-r1

DESCRIPTION="Asynchronous wrapper for Repology API"
HOMEPAGE="
	https://repology-client.sysrq.in/
	https://pypi.org/project/repology-client/
"
SRC_URI="https://git.sr.ht/~cyber/${PN}/archive/${PV}.tar.gz -> ${P}.vcs.tar.gz"

LICENSE="EUPL-1.2"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	>=dev-python/aiohttp-3[${PYTHON_USEDEP}]
	<dev-python/aiohttp-4[${PYTHON_USEDEP}]
	dev-python/aiohttp-client-middlewares[${PYTHON_USEDEP}]
	>=dev-python/pydantic-2[${PYTHON_USEDEP}]
	<dev-python/pydantic-3[${PYTHON_USEDEP}]
	dev-python/yarl[${PYTHON_USEDEP}]
"

EPYTEST_PLUGINS=(
	pytest-asyncio
	pytest-recording
)

distutils_enable_tests pytest

distutils_enable_sphinx docs \
	dev-python/alabaster \
	dev-python/sphinx-prompt
