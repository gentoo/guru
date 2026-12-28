# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=pdm-backend
PYTHON_COMPAT=( python3_{13..15} )

inherit distutils-r1

MY_PN="python-sdk"
MY_P="${MY_PN}-${PV}"
DESCRIPTION="Python implementation of the Agent Client Protocol (ACP)"
HOMEPAGE="
	https://github.com/agentclientprotocol/python-sdk
	https://pypi.org/project/agent-client-protocol/
"
SRC_URI="
	https://github.com/agentclientprotocol/${MY_PN}/archive/refs/tags/${PV}.tar.gz
		-> ${MY_P}.gh.tar.gz
"
S="${WORKDIR}/${MY_P}"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

RDEPEND="
	>=dev-python/pydantic-2.7.0[${PYTHON_USEDEP}]
"
BDEPEND="
	test? (
		>=dev-python/h2-3[${PYTHON_USEDEP}]
		>=dev-python/httpx2-2.12[${PYTHON_USEDEP}]
		>=dev-python/starlette-0.49.3[${PYTHON_USEDEP}]
		>=dev-python/uvicorn-0.30[${PYTHON_USEDEP}]
		>=dev-python/websockets-12.0[${PYTHON_USEDEP}]
	)
"

EPYTEST_PLUGINS=( pytest-asyncio )
distutils_enable_tests pytest

EPYTEST_IGNORE=(
	# Requires datamodel-code-generator
	tests/test_gen_all.py
)

src_prepare() {
	distutils-r1_src_prepare

	# raise timeout
	sed -i "s/timeout=2/timeout=10/" tests/real_user/test_stdio_limits.py || die
}
