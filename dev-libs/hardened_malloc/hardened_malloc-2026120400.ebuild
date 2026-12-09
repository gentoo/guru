# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{13..15} )
inherit python-any-r1 toolchain-funcs

DESCRIPTION="Hardened memory allocator from GrapheneOS"
HOMEPAGE="https://github.com/GrapheneOS/hardened_malloc"
SRC_URI="https://github.com/GrapheneOS/hardened_malloc/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

BDEPEND="test? ( ${PYTHON_DEPS} )"

pkg_setup() {
	use test && python-any-r1_pkg_setup
}

src_prepare() {
	default
	# Respect the user's *FLAGS. Drop upstream's hardening flags too, the
	# Gentoo toolchain already enables them (bug #978162).
	sed -i -e 's/-pipe -O3 -flto //' -e '/-fstack/d' Makefile || die
	if grep -qE -- '-O3|-flto|-fstack' Makefile; then
		die "Makefile still sets -O3/-flto/-fstack-*, update the sed"
	fi

	if use test; then
		sed -i "s/python3/${EPYTHON}/" Makefile || die
	fi

	sed -i -e '/CFLAGS/s/$/ $(CFLAGS)/' \
		-e '/CXXFLAGS/s/$/ $(CXXFLAGS)/' \
		-e '/LDFLAGS/s/$/ $(LDFLAGS)/' \
		test/Makefile || die
}

hm_make() {
	# *FLAGS come from the environment so the Makefile keeps its own. PMS
	# does not guarantee they are exported, so export them here.
	local -x CFLAGS="${CFLAGS}" CXXFLAGS="${CXXFLAGS}" LDFLAGS="${LDFLAGS}"
	emake \
		CC="$(tc-getCC)" \
		CXX="$(tc-getCXX)" \
		CONFIG_NATIVE=false \
		CONFIG_WERROR=false \
		"$@"
}

src_compile() {
	local v suffix
	for v in default light; do
		[[ ${v} == default ]] && suffix= || suffix=-${v}
		LDFLAGS="${LDFLAGS} -Wl,-soname,libhardened_malloc${suffix}.so" \
			hm_make VARIANT="${v}"
	done
}

src_test() {
	# Upstream only supports testing the default variant.
	hm_make test
}

src_install() {
	dolib.so out/libhardened_malloc.so out-light/libhardened_malloc-light.so
	doheader include/h_malloc.h
	dodoc README.md
}

pkg_postinst() {
	elog "hardened_malloc is not used automatically. Either link it into programs:"
	elog "  LDFLAGS=\"\${LDFLAGS} -Wl,--push-state,--no-as-needed,-lhardened_malloc,--pop-state\""
	elog "(exclude ${CATEGORY}/${PN} and your libc via package.env), or preload it:"
	elog "  LD_PRELOAD=${EPREFIX}/usr/$(get_libdir)/libhardened_malloc.so program"
	elog "The light variant is libhardened_malloc-light.so."
	elog "Set vm.max_map_count to at least 1048576 (see the upstream README)."
}
