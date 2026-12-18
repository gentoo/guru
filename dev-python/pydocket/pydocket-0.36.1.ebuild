# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYPI_VERIFY_REPO=https://github.com/chrisguidry/docket
PYTHON_COMPAT=( python3_{13..15} )

inherit distutils-r1 optfeature pypi

DESCRIPTION="A distributed background task system for Python functions"
HOMEPAGE="
	https://docket.lol/
	https://github.com/chrisguidry/docket
	https://pypi.org/project/pydocket/
"
SRC_URI+="
	test? (
		https://raw.githubusercontent.com/chrisguidry/docket/refs/tags/v${PV}/conformance/cron-expressions.json
			-> ${P}-cron-expressions.json
	)
"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

RDEPEND="
	>=dev-python/burner-redis-0.1.7[${PYTHON_USEDEP}]
	>=dev-python/cloudpickle-3.1.1[${PYTHON_USEDEP}]
	>=dev-python/cronsim-2.6[${PYTHON_USEDEP}]
	>=dev-python/opentelemetry-api-1.45.1[${PYTHON_USEDEP}]
	>=dev-python/packaging-26.4[${PYTHON_USEDEP}]
	>=dev-python/prometheus-client-0.21.1[${PYTHON_USEDEP}]
	>=dev-python/py-key-value-aio-0.3.0[${PYTHON_USEDEP}]
	>=dev-python/python-json-logger-2.0.7[${PYTHON_USEDEP}]
	>=dev-python/redis-6.2[${PYTHON_USEDEP}]
	>=dev-python/rich-13.9.4[${PYTHON_USEDEP}]
	>=dev-python/typer-0.15.1[${PYTHON_USEDEP}]
	>=dev-python/typing-extensions-4.12.0[${PYTHON_USEDEP}]
	>=dev-python/uncalled-for-0.6.3[${PYTHON_USEDEP}]
	>=dev-python/watchfiles-1.1.1[${PYTHON_USEDEP}]
"

# cachetools via py-key-value-aio[memory]
BDEPEND="
	test? (
		>=dev-python/cachetools-5.0.0[${PYTHON_USEDEP}]
		>=dev-python/docker-7.1.0[${PYTHON_USEDEP}]
		>=dev-python/opentelemetry-sdk-1.33.0[${PYTHON_USEDEP}]
	)
"

EPYTEST_PLUGINS=( pytest-{asyncio,timeout} )
EPYTEST_XDIST=1
distutils_enable_tests pytest

EPYTEST_DESELECT=(
	# requires dev-python/opentelemetry-exporter-prometheus
	tests/instrumentation/test_export.py::test_exports_metrics_as_prometheus_metrics
)

src_prepare() {
	distutils-r1_src_prepare

	# no coverage
	sed -i \
		-e '/--cov/d' \
		-e '/--numprocesses/d' \
		-e '/--maxprocesses/d' \
		pyproject.toml || die
	rm tests/sitecustomize.py || die

	if use test; then
		mkdir "${WORKDIR}/conformance" || die
		cp "${DISTDIR}/${P}-cron-expressions.json" "${WORKDIR}/conformance/cron-expressions.json" || die
	fi
}

python_test() {
	local -x REDIS_VERSION="memory"
	epytest
}

pkg_postinst() {
	optfeature "metrics" dev-python/opentelemetry-sdk
}
