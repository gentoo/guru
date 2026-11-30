# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake gnome2-utils

DESCRIPTION="GTK-plugin for global menu on Plasma Wayland"
HOMEPAGE="https://github.com/guiodic/appmenu-gtk-module-wayland"
SRC_URI="https://github.com/guiodic/appmenu-gtk-module-wayland/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/glib:2
	dev-libs/libdbusmenu[gtk3]
	dev-libs/wayland
	sys-apps/dbus
	x11-libs/gtk+:3[wayland]
	x11-libs/libX11
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-libs/glib:2
	virtual/pkgconfig
"

pkg_postinst() {
	gnome2_schemas_update

	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "Session script installed to /etc/profile.d/${PN}.sh (log out and back in)."
		elog "For TTY Wayland launches, source /etc/profile.d/${PN}.sh in your compositor startup."
		elog "For systemd user sessions, enable the service:"
		elog "  systemctl --user enable --now ${PN}.service"
	fi
}

pkg_postrm() {
	gnome2_schemas_update
}
