# Copyright 1999-2027 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=flit
PYTHON_COMPAT=( python3_{13..14} )

inherit distutils-r1

DESCRIPTION="Versatile replacement for vmstat, iostat and ifstat (clone of dstat)"
HOMEPAGE="https://github.com/scottchiefbaker/dool"

if [[ ${PV} == 9999 ]]; then
	EGIT_REPO_URI="https://github.com/scottchiefbaker/dool.git"
	inherit git-r3
else
	SRC_URI="
		https://github.com/scottchiefbaker/dool/archive/refs/tags/v${PV}.tar.gz
			-> ${P}.gh.tar.gz
	"
	KEYWORDS="~amd64 ~arm64 ~mips ~ppc ~ppc64 ~sparc ~x86"
fi

LICENSE="GPL-3+"
SLOT="0"

python_prepare_all() {
	distutils-r1_python_prepare_all

	# Create the package layout expected by pyproject.toml, see
	# packaging/pypi.py and https://github.com/scottchiefbaker/dool/pull/80
	mv dool __main__.py || die
	mkdir dool || die
	mv __main__.py plugins dool/ || die

	cat <<-EOF > dool/__init__.py || die
		"""${DESCRIPTION}"""
		__version__ = "${PV}"
	EOF

	# Adjust the unit tests to the new layout
	sed -i \
		-e "s|'\.\.', 'dool'|&, '__main__.py'|" \
		-e "s|'\.\.', 'plugins'|'..', 'dool', 'plugins'|" \
		tests/*.py || die
}

python_test() {
	"${EPYTHON}" tests/run_tests.py || die "Tests failed with ${EPYTHON}"

	# Smoke test the installed package. Avoid --all-plugins, as it probes
	# for (and may fail due to) services running on the host.
	dool --version || die
	dool -taf 1 2 || die

	# One at a time, as dool only fails if none of the plugins can be loaded
	local plugin
	for plugin in mem-percent proc-count top-cpu top-mem; do
		dool --${plugin} 1 1 || die "${plugin} plugin failed with ${EPYTHON}"
	done
}

python_install_all() {
	local HTML_DOCS=( docs/*.html )
	distutils-r1_python_install_all

	doman docs/dool.1
}
