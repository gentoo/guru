# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

SEC_KEYS_VALIDPGPKEYS=(
	# As per https://docs.getmonero.org/interacting/verify-monero-binaries/
	81AC591FE9C4B65C5806AFC3F0AF4D462A0BDF92:binaryfate:manual
)

inherit sec-keys

DESCRIPTION="OpenPGP keys of Monero developers"
HOMEPAGE="https://www.getmonero.org"
SRC_URI+="
	https://raw.githubusercontent.com/monero-project/monero/aa9ba3064e4b59f7c378561f2716ca129bc7f846/utils/gpg_keys/binaryfate.asc
	-> binaryfate_${P}.asc
"

SLOT="0"
KEYWORDS="~amd64"
