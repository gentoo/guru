# Copyright 2026 Gentoo Authors
# Distributed under the terms of the Apache License 2.0

EAPI=8

PYTHON_COMPAT=( python3_{13..15} )
DISTUTILS_USE_PEP517=hatchling
inherit distutils-r1 pypi

DESCRIPTION="The agentic frontend framework that even humans can use"
HOMEPAGE="
	https://prefab.prefect.io/
	https://github.com/PrefectHQ/prefab
	https://pypi.org/project/prefab-ui/
"

# prefab-ui uses Pyodide (Wasm CPython) within Deno for its sandbox.
# 0.22.0 dropped deno.land/std dependencies, obviating the need for a vendor
# tarball. We fetch the npm dependencies and Pyodide Wasm wheels directly via
# SRC_URI to run the test suite offline.
#
# Package versions can be extracted via:
# $ python -c 'import json; \
#     print("\n".join(json.load(open("src/prefab_ui/sandbox/deno.lock"))["npm"]))'
# $ curl -sL \
#     "https://cdn.jsdelivr.net/pyodide/v${PYODIDE_VER}/full/pyodide-lock.json" \
#     | python -c 'import json, sys; pkgs=set(sys.argv[1].split()); \
#       print("\n".join(sorted(v["file_name"] \
#       for k, v in json.load(sys.stdin)["packages"].items() if k in pkgs)))' \
#     "annotated-types pydantic pydantic-core typing-extensions"
PYODIDE_VER="0.27.8"
WS_VER="8.22.0"
PYODIDE_WHEELS=(
	annotated_types-0.6.0-py3-none-any.whl
	pydantic-2.10.5-py3-none-any.whl
	pydantic_core-2.27.2-cp312-cp312-pyodide_2024_0_wasm32.whl
	typing_extensions-4.11.0-py3-none-any.whl
)
SRC_URI+="
	test? (
		https://registry.npmjs.org/pyodide/-/pyodide-${PYODIDE_VER}.tgz -> pyodide-${PYODIDE_VER}.npm.tgz
		https://registry.npmjs.org/ws/-/ws-${WS_VER}.tgz -> ws-${WS_VER}.npm.tgz

		${PYODIDE_WHEELS[@]/#/https://cdn.jsdelivr.net/pyodide/v${PYODIDE_VER}/full/}
	)
"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

RDEPEND="
	dev-lang/deno-bin
	>=dev-python/pydantic-2.11[${PYTHON_USEDEP}]
	>=dev-python/cyclopts-4[${PYTHON_USEDEP}]
	>=dev-python/rich-13[${PYTHON_USEDEP}]
"
BDEPEND="
	test? (
		dev-python/jsonschema[${PYTHON_USEDEP}]
	)
"

EPYTEST_PLUGINS=( pytest-{asyncio,timeout} )
EPYTEST_XDIST=1
distutils_enable_tests pytest

src_unpack() {
	# Remember to update unpack logic if PYPI_VERIFY_REPO is set
	[[ -n ${PYPI_VERIFY_REPO} ]] && die

	local sdist_url=$(pypi_sdist_url)
	unpack "${sdist_url##*/}"

	if use test; then
		local sandbox="${S}/src/prefab_ui/sandbox"
		mkdir -p "${sandbox}/node_modules" || die

		local f pkg
		for f in ${A}; do
			case "${f}" in
				*.npm.tgz)
					pkg="${f%-[0-9]*.npm.tgz}"
					mkdir -p "${sandbox}/node_modules/${pkg}" || die
					tar -xzf "${DISTDIR}/${f}" --strip-components=1 \
						-C "${sandbox}/node_modules/${pkg}" || die
					;;
			esac
		done

		local whl
		for whl in "${PYODIDE_WHEELS[@]}"; do
			cp "${DISTDIR}/${whl}" "${sandbox}/node_modules/pyodide/" || die
		done
	fi
}

src_prepare() {
	default

	if use test; then
		local sandbox="${S}/src/prefab_ui/sandbox"

		# Prevent network access to perform lockfile upgrade
		sed -i 's/"version": "4"/"version": "5"/' "${sandbox}/deno.lock" || die

		# Use unpacked, flat node_modules/ directly
		cat > "${sandbox}/deno.json" <<-EOF || die
		{
		  "nodeModulesDir": "manual"
		}
		EOF
	fi
}

python_test() {
	cp -a "${BUILD_DIR}"/{install,test} || die
	local -x PATH=${BUILD_DIR}/test/usr/bin:${PATH}

	local base_dir="${BUILD_DIR}/test/usr/lib/${EPYTHON}"
	local sandbox_dir="${base_dir}/site-packages/prefab_ui/sandbox"

	cp -a "${S}/skills" "${base_dir}" || die

	# Copy vendored Deno dependencies and Pyodide wheels
	cp -a \
		"${S}/src/prefab_ui/sandbox/deno."{lock,json} \
		"${S}/src/prefab_ui/sandbox/node_modules" \
		"${sandbox_dir}/" || die

	# Show full error messages from Pyodide and use deno.json
	sed \
		-e 's/err\[-1000:\]/err/' \
		-e '/--no-config/d' \
		-i "${sandbox_dir}/_pyodide.py" || die

	local EPYTEST_IGNORE=(
		tests/test_packaging.py
	)

	local -x DENO_NO_REMOTE=1
	epytest
}
