# Copyright 2023-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_1{3..4} )

inherit distutils-r1

DESCRIPTION="HTTP REST client, simplified for Python"
HOMEPAGE="
	https://github.com/sendgrid/python-http-client
	https://pypi.org/project/python-http-client/
"
SRC_URI="
	https://github.com/sendgrid/${PN}/archive/refs/tags/${PV}.tar.gz -> ${P}.gh.tar.gz
"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

DOCS=( README.rst {USAGE,USE_CASES}.md )

BDEPEND="
	dev-python/setuptools[${PYTHON_USEDEP}]
	test? ( dev-python/mock[${PYTHON_USEDEP}] )
"

src_prepare() {
	default
	# Upstream checks the date in the LICENSE file for the current year
	sed -i "s/2022/$(date +%Y)/g" LICENSE || die
}

distutils_enable_tests unittest
