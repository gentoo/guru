# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit unpacker desktop eapi9-pipestatus xdg

DESCRIPTION="Sable, a Matrix client"
HOMEPAGE="https://sable.moe"

if [[ "${PV}" == *rc* ]]; then
	rc_part="$(ver_cut 5)"
	common_part="$(ver_cut 1-3)-nightly.${rc_part::2}.${rc_part:2}.g0091de"
	LINK_PART="nightly-${common_part}/sable-${common_part}"
	SABLE_PATH="opt/Sable Nightly"

	DESTDIR="/opt/${PN}-nightly"
	SLOT="nightly"
else
	LINK_PART="v${PV}/sable-${PV}"
	SABLE_PATH="opt/Sable"

	DESTDIR="/opt/${PN}"
	SLOT="stable"
fi

for arch in amd64 arm64; do
	SRC_URI+="
		${arch}? (
			https://git.sable.moe/SableClient/sable-next/releases/download/${LINK_PART}-${arch}.deb ->
			${P}-${arch}.deb
		)
	"
done

S="${WORKDIR}"
LICENSE="AGPL-3+"
KEYWORDS="-* ~amd64 ~arm64"
RESTRICT="strip"

RDEPEND="
	app-accessibility/at-spi2-core:2
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	dev-util/desktop-file-utils
	media-libs/alsa-lib
	media-libs/libpulse
	media-libs/mesa
	media-video/pipewire
	net-print/cups
	sys-apps/dbus
	sys-apps/util-linux
	virtual/libudev
	x11-libs/cairo
	x11-libs/gtk+:3
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/libnotify
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/pango
	x11-misc/xdg-utils
"

QA_PREBUILT="
	${DESTDIR:1}/*
	${DESTDIR:1}/resources/app.asar.unpacked/dist/*
"

QA_FLAGS_IGNORED="${QA_PREBUILT}"

src_install() {
	rm -f "${SABLE_PATH}/resources/app-update.yml" || die
	echo 'gentoo::guru' > "${SABLE_PATH}/resources/package-type" || die

	local opt_path="${SABLE_PATH}"
	find . -type f -print0 | xargs --null sed -i "s|/${opt_path}|${DESTDIR}|gI"
	pipestatus || die
	find "${opt_path}" | while IFS='' read -r line; do
		local dir_name="$(dirname "${line}")"
		dir_name="${DESTDIR}/${dir_name##"${opt_path}"}"
		if [[ ! -d "${line}" && -x "${line}" ]]; then
			exeinto "${dir_name}"
			doexe "${line}"
		elif [[ ! -s "${line}" && -d "${line}" ]]; then
			insinto "${dir_name}"
			doins -r "${line}"
		elif [[ ! -d "${line}" ]]; then
			insinto "${dir_name}"
			doins "${line}"
		fi
	done

	domenu usr/share/applications/*.desktop
	gzip --decompress usr/share/doc/*/changelog.gz || die
	dodoc usr/share/doc/*/changelog
	doicon -s 512x512 usr/share/icons/hicolor/512x512/apps/*.png
}
