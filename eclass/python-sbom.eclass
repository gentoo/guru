# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

# @ECLASS: python-sbom.eclass
# @MAINTAINER:
# bakedsnake <bakedsnake@vagrantz.xyz>
# @AUTHOR:
# bakedsnake ( Gil Ferrand ) <bakedsnake@vagrantz.xyz>
# @SUPPORTED_EAPIS: 8
# @PROVIDES: distutils-r1
# @BLURB: Support for python-sbom builds

case ${EAPI} in
	8) ;;
	*) die "${ECLASS}: EAPI ${EAPI:-0} not supported" ;;
esac

if [[ -z "${_PYTHON_SBOM_ECCLASS}" ]]; then
_PYTHON_SBOM_ECCLASS=1

if [[ "${DISTUTILS_USE_PEP517}" == "no" ]]; then
	die "${ECLASS} requires a PEP 517 build system"
fi

if [[ "${DISTUTILS_USE_PEP517}" == "standalone" ]]; then
	die "${ECLASS} does not support standalone builds"
fi

inherit distutils-r1

BDEPEND+=" app-misc/yq"
if [[ "${DISTUTILS_SINGLE_IMPL}" ]]; then
	BDEPEND+="$(python_gen_cond_dep ' dev-python/python-sbom[${PYTHON_USEDEP}]')"
else
	BDEPEND+=" dev-python/python-sbom[${PYTHON_USEDEP}]"
fi

# @FUNCTION: _python-sbom_get_backend
# @INTERNAL
# @DESCRIPTION:
# Print the build-backend declared in pyproject.toml
_python-sbom_get_backend() {
	debug-print-function ${FUNCNAME} "$@"

	[[ -f pyproject.toml ]] ||
		die "${ECLASS}: pyproject.toml not found"

	_PYTHON_SBOM_BACKEND=$(
		tomlq -r '."build-system"."build-backend" // ""' pyproject.toml
	) || die "failed to parse pyproject.toml"
}

# @FUNCTION: _python-sbom_set_backend
# @USAGE: <distutils_backend> [upstream_backend]
# @INTERNAL
# @DESCRIPTION:
# Set python-sbom as the backend in pyproject.toml
_python-sbom_set_backend() {
	debug-print-function ${FUNCNAME} "$@"

	local distutils_backend=${1} upstream_backend=${2}
	local backend=${upstream_backend:-${distutils_backend}}

	tomlq -t -T --in-place --arg backend "${backend}" '
		."build-system" = (."build-system" // {}) |
		."build-system"."build-backend" = "python_sbom.backend" |
		.tool = (.tool // {}) |
		.tool."python-sbom" = (.tool."python-sbom" // {}) |
		.tool."python-sbom"."build-backend" = $backend

	' pyproject.toml || die "failed to rewrite pyproject.toml"

	einfo "pyproject.toml has been set with python-sbom backend"
}

# @FUNCTION: _distutils-r1_get_backend
# @INTERNAL
# @DESCRIPTION:
# Override distutils-r1 backend selection, making every
# wheel build through the python-sbom backend
_distutils-r1_get_backend() {
	debug-print-function ${FUNCNAME} "$@"

	local distutils_backend
	distutils_backend=$(_distutils-r1_key_to_backend "${DISTUTILS_USE_PEP517}") ||
		die

	_python-sbom_get_backend
	local upstream_backend=${_PYTHON_SBOM_BACKEND}

	if [[ "${upstream_backend}" == "python_sbom.backend" ]]; then
		local backend=$(
			tomlq -r '.tool."python-sbom"."build-backend" // ""' pyproject.toml
		) || die "could not get python-sbom build backend"

		if [[ -n "${backend}" &&
		"${backend%:__legacy__}" != "${distutils_backend%:__legacy__}" ]]; then
			eerror "build backend does not match distutils backend"
			die "fix DISTUTILS_USE_PEP517 in ebuild"
		fi
	else
		_python-sbom_set_backend "${distutils_backend}" "${upstream_backend}"

		# validate and reset
		_python-sbom_get_backend
		upstream_backend=${_PYTHON_SBOM_BACKEND}
		if [[ "${upstream_backend}" != "python_sbom.backend" ]]; then
			die "failed to update pyproject.toml, build-backend is ${upstream_backend}"
		fi
	fi

	echo ${_PYTHON_SBOM_BACKEND}
}

fi

# @FUNCTION: python-sbom_src_prepare
# @DESCRIPTION:
# Passthrough to distutils-r1_src_prepare.
python-sbom_src_prepare() {
	debug-print-function ${FUNCNAME} "$@"

	distutils-r1_src_prepare "$@"
}

if [[ ! "${DISTUTILS_OPTIONAL}" ]]; then
	EXPORT_FUNCTIONS src_prepare
fi
