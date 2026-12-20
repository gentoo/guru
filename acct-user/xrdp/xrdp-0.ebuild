# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit acct-user

ACCT_USER_ID=-1
ACCT_USER_GROUPS=( xrdp )

acct-user_add_deps
