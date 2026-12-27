# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYTHON_COMPAT=( python3_{13..15} )

STAINLESS_SPEC_PATH="api_reference/openapi.transformed.yml"
# See https://github.com/openai/openai-python/blob/main/scripts/mock
STAINLESS_MOCK_SERVER_VERSION=0.22.1
STAINLESS_MOCK_SERVER_PACKAGE_JSON="${FILESDIR}/${PN}-2.44.0-mock-server-package.json"

inherit distutils-r1 stainless-python

MY_PN="openai-python"
MY_P="${MY_PN}-${PV}"
DESCRIPTION="The official Python library for the openai API"
HOMEPAGE="
	https://github.com/openai/openai-python
	https://pypi.org/project/openai/
"
SRC_URI+="
	https://github.com/openai/${MY_PN}/archive/refs/tags/v${PV}.tar.gz
		-> ${MY_P}.gh.tar.gz
"
S="${WORKDIR}/${MY_P}"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

RDEPEND="
	>=dev-python/anyio-4.10.0[${PYTHON_USEDEP}]
	>=dev-python/distro-1.7.0[${PYTHON_USEDEP}]
	>=dev-python/httpx2-2.12.0[${PYTHON_USEDEP}]
	>=dev-python/jiter-0.16.0[${PYTHON_USEDEP}]
	>=dev-python/pydantic-1.10.13[${PYTHON_USEDEP}]
	dev-python/sniffio[${PYTHON_USEDEP}]
	>=dev-python/typing-extensions-4.14[${PYTHON_USEDEP}]
"

BDEPEND="
	test? (
		>=dev-python/aiohttp-3.14.4[${PYTHON_USEDEP}]
		>=dev-python/botocore-1.44.19[${PYTHON_USEDEP}]
		>=dev-python/griffelib-1[${PYTHON_USEDEP}]
		>=dev-python/multidict-6.9.1[${PYTHON_USEDEP}]
		>=dev-python/numpy-1[${PYTHON_USEDEP}]
		>=dev-python/trio-0.22.2[${PYTHON_USEDEP}]
		>=dev-python/websockets-13[${PYTHON_USEDEP}]
		>=dev-python/yarl-1.25.1[${PYTHON_USEDEP}]
	)
"

EPYTEST_PLUGINS=(
	inline-snapshot
	pytest-{asyncio,xdist}
)
distutils_enable_tests pytest

EPYTEST_IGNORE=(
	# Flakey
	tests/test_embedding_queue_billing.py
)
EPYTEST_DESELECT=(
	# network
	"tests/test_tls_hostname.py::test_async_tls_verifies_configured_hostname[aiohttp-False]"
	"tests/test_tls_hostname.py::test_async_tls_verifies_configured_hostname[aiohttp-True]"
)
