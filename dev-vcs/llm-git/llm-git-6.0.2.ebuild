# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYTHON_COMPAT=( python3_{14..15} )

inherit distutils-r1 eapi9-pipestatus

PATCHES=( "${FILESDIR}/${P}-optional-tree-sitter.patch" )

DESCRIPTION="AI-powered git commit message generator using LLMs via OpenAI-compat APIs"
HOMEPAGE="https://github.com/can1357/llm-git"
SRC_URI="https://github.com/can1357/${PN}/archive/v${PV}/${P}.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="test"

RDEPEND="
	>=dev-python/httpx2-2.4.0[${PYTHON_USEDEP}]
	dev-python/blake3[${PYTHON_USEDEP}]
	dev-python/jinja2[${PYTHON_USEDEP}]
	>=dev-python/markdown-it-py-4.3.0[${PYTHON_USEDEP}]
	>=dev-python/ruamel-yaml-0.19.1[${PYTHON_USEDEP}]
	>=dev-python/tinycss2-1.5.1[${PYTHON_USEDEP}]
	>=dev-python/tree-sitter-0.26.1[${PYTHON_USEDEP}]
	dev-vcs/git
"

src_prepare() {
	grep -rl '^import httpx$' lgit tests |
		xargs -r sed -i -e 's/^import httpx$/import httpx2 as httpx/'
	pipestatus || die
	sed -i 's/"httpx"/"httpx2"/' pyproject.toml || die
	distutils-r1_src_prepare
}
