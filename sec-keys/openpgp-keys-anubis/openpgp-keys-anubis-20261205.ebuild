# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

SEC_KEYS_VALIDPGPKEYS=(
	"6E0A732DA389BD84A94671A950DECCC1CAFDD9B6:anubis:manual"
)

inherit sec-keys

DESCRIPTION="OpenPGP keys used to sign Anubis releases"
HOMEPAGE="https://anubis.techaro.lol/docs/developer/crypto/"
SRC_URI="https://github.com/TecharoHQ/anubis/releases/download/v1.29.0/package-signing-2026-12-05.asc -> ${P}.asc"
S="${WORKDIR}"

LICENSE="public-domain"
SLOT="0"
KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~hppa ~m68k ~mips ~ppc ~ppc64 ~riscv ~s390 ~sparc ~x86"
