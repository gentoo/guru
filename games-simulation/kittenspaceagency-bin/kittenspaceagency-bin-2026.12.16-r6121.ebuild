# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop wrapper

# wrapper does not support EAPI=9 yet

MY_PN="${PN%-bin}"

DESCRIPTION="A space flight and rocketry simulation"
HOMEPAGE="https://ksa.ahwoo.com"
SRC_URI="
	amd64? (
		ksa_linux_v${PV}.${PR#r}.tar.gz
	)
"
S="${WORKDIR}"
LICENSE="all-rights-reserved"

SLOT="0"
KEYWORDS="-* ~amd64"

RESTRICT="mirror strip fetch"

BDEPEND="dev-util/patchelf"
RDEPEND="
	media-libs/vulkan-loader
	virtual/dotnet-sdk:10.0
"

QA_PREBUILT="*"

src_prepare() {
	default

	# scanelf: rpath_security_checks(): Security problem NULL DT_RUNPATH in
	# /var/tmp/portage/.../libRakNetDLL.so
	patchelf --remove-rpath libRakNetDLL.so || die

	# This should only be needed when debugging the game.  Since it introduces
	# an additional dependency (dev-util/lttng-ust), it seems simpler to just
	# remove it.
	rm --force libcoreclrtraceptprovider.so || die
}

src_install() {
	insinto "/opt/${MY_PN}"
	doins -r .

	exeinto "/opt/${MY_PN}"
	doexe "KSA"
	doexe "Brutal.Monitor.Subprocess"

	make_wrapper ${MY_PN} ./KSA /opt/${MY_PN}

	make_desktop_entry --eapi9 ${MY_PN} \
		-d "${MY_PN}" \
		-n "Kitten Space Agency" \
		-C "${DESCRIPTION}"
}
