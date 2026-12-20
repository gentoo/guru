# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYTHON_COMPAT=( python3_{13..15} )

STAINLESS_SPEC_PATH=scripts/mock-spec.json
# See https://github.com/anthropics/anthropic-sdk-python/blob/main/scripts/mock
STAINLESS_MOCK_SERVER_VERSION=0.22.1
STAINLESS_MOCK_SERVER_PACKAGE_JSON="${FILESDIR}/${PN}-0.116.0-mock-server-package.json"

inherit distutils-r1 optfeature stainless-python

MY_PN="anthropic-sdk-python"
MY_P="${MY_PN}-${PV}"
DESCRIPTION="The official Python library for the anthropic API"
HOMEPAGE="
	https://github.com/anthropics/anthropic-sdk-python
	https://pypi.org/project/anthropic
"
SRC_URI+="
	https://github.com/anthropics/${MY_PN}/archive/refs/tags/v${PV}.tar.gz
		-> ${MY_P}.gh.tar.gz
"
S="${WORKDIR}/${MY_P}"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

RDEPEND="
	>=dev-python/anyio-4.1.0[${PYTHON_USEDEP}]
	>=dev-python/docstring-parser-0.15[${PYTHON_USEDEP}]
	>=dev-python/httpx2-2.0.0[${PYTHON_USEDEP}]
	>=dev-python/jiter-0.4.0[${PYTHON_USEDEP}]
	>=dev-python/opentelemetry-api-1.1.0[${PYTHON_USEDEP}]
	>=dev-python/pydantic-1.10.0[${PYTHON_USEDEP}]
	>=dev-python/sniffio-1[${PYTHON_USEDEP}]
	>=dev-python/truststore-0.10.5[${PYTHON_USEDEP}]
	>=dev-python/typing-extensions-4.14[${PYTHON_USEDEP}]
"

BDEPEND="
	>=dev-python/hatch-fancy-pypi-readme-22.4[${PYTHON_USEDEP}]
	test? (
		>=dev-python/aiohttp-3.10.0[${PYTHON_USEDEP}]
		>=dev-python/boto3-1.28.57[${PYTHON_USEDEP}]
		>=dev-python/botocore-1.31.57[${PYTHON_USEDEP}]
		>=dev-python/dirty-equals-0.6.0[${PYTHON_USEDEP}]
		>=dev-python/griffelib-1[${PYTHON_USEDEP}]
		$(python_gen_cond_dep '
			>=dev-python/google-auth-2[${PYTHON_USEDEP}]
		' python3_{13..14})
		>=dev-python/mcp-1.0[${PYTHON_USEDEP}]
		dev-python/opentelemetry-sdk[${PYTHON_USEDEP}]
		>=dev-python/rich-13.7.1[${PYTHON_USEDEP}]
		>=dev-python/standardwebhooks-1.0.1[${PYTHON_USEDEP}]
	)
"

EPYTEST_PLUGINS=(
	http-snapshot
	hypothesis
	inline-snapshot
	pytest-{asyncio,xdist}
	respx
	time-machine
)
distutils_enable_tests pytest

src_prepare() {
	default

	gunzip scripts/mock-spec.json.gz || die

	# LD_PRELOAD and SANDBOX_* vars cause assertion failures
	sed '/def test_the_shared_table(/a \    if area == "env": pytest.skip("Portage pollutes environment")' \
		-i tests/secure_process/test_secure_process.py || die
}

python_test() {
	local EPYTEST_IGNORE=(
		# dev-python/ruff
		tests/test_lint.py
	)
	if ! has_version "dev-python/google-auth[${PYTHON_USEDEP}]"; then
		EPYTEST_IGNORE+=(
			tests/cloud_clients/test_vertex.py
			tests/lib/test_vertex.py
		)
	fi

	local EPYTEST_DESELECT=(
		# Throws different exception (boto3)
		"tests/lib/test_aws_auth.py::TestCredentialsEndpoint::test_lost_connection_raises_connection_error[cut_off_body]"
		"tests/lib/test_aws_auth.py::TestCredentialsEndpoint::test_async_lost_connection_raises_connection_error[cut_off_body]"

		# Suspected upstream misconfiguration
		"tests/test_open_telemetry.py::TestPropagationOption::test_signed_request_without_propagation_keeps_a_valid_signature"

		# Flaky hypothesis test
		"tests/lib/tools/test_session_runner_properties.py::test_oracle_finds_no_violation_in_any_schedule_of_actions_and_faults"
	)

	epytest
}

pkg_postinst() {
	optfeature "alternative async HTTP client support" \
		"dev-python/aiohttp"
	optfeature "Google Cloud Vertex AI integration" \
		">=dev-python/google-auth-2 dev-python/requests"
	optfeature "Amazon Web Services (AWS) Bedrock integration" \
		">=dev-python/boto3-1.28.57 >=dev-python/botocore-1.31.57"
	optfeature "Model Context Protocol (MCP) support" \
		">=dev-python/mcp-1.0"
}
