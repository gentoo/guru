# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson xdg systemd readme.gentoo-r1

DESCRIPTION="Fast file search utility, inspired by Everything Search Engine"
HOMEPAGE="https://github.com/cboxdoerfer/fsearch"
SRC_URI="
	https://github.com/cboxdoerfer/fsearch/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz
"

# or-later unknown
LICENSE="GPL-2+"
SLOT="0"
KEYWORDS="~amd64"

# latter half suggested by gentoo QA deps checker
DEPEND="
	dev-libs/glib:2
	dev-libs/libpcre2:=
	dev-libs/icu:=
	x11-libs/gtk+:3

	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/pango
"
RDEPEND="${DEPEND}"
BDEPEND="
	dev-util/itstool
	sys-devel/gettext
"

DOC_CONTENTS="""To enable automatic database updates,
add \`fsearch --update-database\` to your crontab, or run this on systemd:
\`systemctl --user enable fsearch-update-database.timer\`."""
DISABLE_AUTOFORMATTING="to make commands copying less annoying"
# XXX: unconfigurable automagic detecting inotify/fanotify support

src_test() {
	meson_src_test
}

src_install() {
	default
	meson_src_install
	systemd_douserunit "${FILESDIR}/fsearch-update-database.service"
	systemd_douserunit "${FILESDIR}/fsearch-update-database.timer"
	readme.gentoo_create_doc
}

pkg_postinst() {
	readme.gentoo_print_elog
}
