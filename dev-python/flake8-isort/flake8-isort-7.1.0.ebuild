# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYTHON_COMPAT=( python3_{12..14} )

inherit distutils-r1 pypi

DESCRIPTION="flake8 plugin that integrates isort"
HOMEPAGE="https://github.com/gforcada/flake8-isort"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-python/flake8[${PYTHON_USEDEP}]
	>=dev-python/isort-5.0.0[${PYTHON_USEDEP}]
	"
DOCS=( README.md CHANGES.md )

EPYTEST_PLUGINS=()
distutils_enable_tests pytest

python_test() {
	epytest run_tests.py
}
