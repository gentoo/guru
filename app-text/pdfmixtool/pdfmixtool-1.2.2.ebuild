# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake xdg

DESCRIPTION="An application to split, merge, rotate and mix PDF files"
HOMEPAGE="https://gitlab.com/scarpetta/pdfmixtool"
SRC_URI="https://gitlab.com/scarpetta/pdfmixtool/-/archive/v${PV}/pdfmixtool-v${PV}.tar.bz2 -> ${P}.tar.bz2"

S="${WORKDIR}/${PN}-v${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-text/poppler[qt6]
	app-text/qpdf
	dev-qt/qtbase:6[widgets,xml]
	dev-qt/qtsvg:6
	dev-qt/qttools:6[linguist]
	media-gfx/imagemagick[cxx]
"

src_prepare() {
	sed '/^cmake_minimum_required/ s/(.*)/(VERSION 3.10)/' \
		-i CMakeLists.txt || die

	cmake_src_prepare
}
