# Copyright 2022-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit shards

MY_PN="${PN}.cr"
DESCRIPTION="Selenium library for Crystal"
HOMEPAGE="
	https://crystal-loot.github.io/selenium.cr/
	https://github.com/crystal-loot/selenium.cr
"
SRC_URI="https://github.com/crystal-loot/${MY_PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${MY_PN}-${PV}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"

RESTRICT="test"
PROPERTIES="test? ( test_network )"

BDEPEND="
	test? (
		dev-crystal/webdrivers
		|| (
			www-client/firefox:*
			www-client/firefox-bin:*
		)
	)
"

src_test() {
	local -x SELENIUM_BROWSER=firefox
	shards_src_test --tag "~firefox"
}
