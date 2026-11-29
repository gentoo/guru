# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

LLVM_COMPAT=( {17..22} )
PYTHON_COMPAT=( python3_{13..14} )
inherit flag-o-matic llvm-r2 python-single-r1

DESCRIPTION="A high-level, general-purpose, multi-paradigm, compiled programming language"
HOMEPAGE="https://www.swift.org"

MY_ARGUMENT_PARSER_PV=1.8.2
MY_ASN1_PV=1.7.5
MY_ASYNC_ALGORITHMS_PV=1.1.7
MY_ATOMICS_PV=1.3.1
MY_CERTIFICATES_PV=1.21.2
MY_COLLECTIONS_PV=1.7.6
MY_CRYPTO_PV=5.2.0
MY_LOG_PV=1.17.2
MY_NIO_PV=2.105.2
MY_NUMERICS_PV=1.1.1
MY_SYSTEM_PV=1.9.0
MY_MIMALLOC_PV=3.7.1
MY_SUBPROCESS_PV=1.0.2
MY_TOOLCHAIN_SQLITE_PV=1.0.13

SRC_URI="
	https://github.com/apple/swift-argument-parser/archive/refs/tags/${MY_ARGUMENT_PARSER_PV}.tar.gz -> swift-argument-parser-${MY_ARGUMENT_PARSER_PV}.tar.gz
	https://github.com/apple/swift-asn1/archive/refs/tags/${MY_ASN1_PV}.tar.gz -> swift-asn1-${MY_ASN1_PV}.tar.gz
	https://github.com/apple/swift-async-algorithms/archive/refs/tags/${MY_ASYNC_ALGORITHMS_PV}.tar.gz -> swift-async-algorithms-${MY_ASYNC_ALGORITHMS_PV}.tar.gz
	https://github.com/apple/swift-atomics/archive/refs/tags/${MY_ATOMICS_PV}.tar.gz -> swift-atomics-${MY_ATOMICS_PV}.tar.gz
	https://github.com/apple/swift-certificates/archive/refs/tags/${MY_CERTIFICATES_PV}.tar.gz -> swift-certificates-${MY_CERTIFICATES_PV}.tar.gz
	https://github.com/apple/swift-collections/archive/refs/tags/${MY_COLLECTIONS_PV}.tar.gz -> swift-collections-${MY_COLLECTIONS_PV}.tar.gz
	https://github.com/apple/swift-crypto/archive/refs/tags/${MY_CRYPTO_PV}.tar.gz -> swift-crypto-${MY_CRYPTO_PV}.tar.gz
	https://github.com/apple/swift-log/archive/refs/tags/${MY_LOG_PV}.tar.gz -> swift-log-${MY_LOG_PV}.tar.gz
	https://github.com/apple/swift-nio/archive/refs/tags/${MY_NIO_PV}.tar.gz -> swift-nio-${MY_NIO_PV}.tar.gz
	https://github.com/apple/swift-numerics/archive/refs/tags/${MY_NUMERICS_PV}.tar.gz -> swift-numerics-${MY_NUMERICS_PV}.tar.gz
	https://github.com/apple/swift-system/archive/refs/tags/${MY_SYSTEM_PV}.tar.gz -> swift-system-${MY_SYSTEM_PV}.tar.gz
	https://github.com/microsoft/mimalloc/archive/refs/tags/v${MY_MIMALLOC_PV}.tar.gz -> mimalloc-${MY_MIMALLOC_PV}.tar.gz
	https://github.com/swiftlang/indexstore-db/archive/refs/tags/${P}-RELEASE.tar.gz -> indexstore-db-${PV}.tar.gz
	https://github.com/swiftlang/llvm-project/archive/refs/tags/${P}-RELEASE.tar.gz -> llvm-project-${PV}.tar.gz
	https://github.com/swiftlang/sourcekit-lsp/archive/refs/tags/${P}-RELEASE.tar.gz -> sourcekit-lsp-${PV}.tar.gz
	https://github.com/swiftlang/swift-build/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-build-${PV}.tar.gz
	https://github.com/swiftlang/swift-cmark/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-cmark-${PV}.tar.gz
	https://github.com/swiftlang/swift-corelibs-foundation/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-corelibs-foundation-${PV}.tar.gz
	https://github.com/swiftlang/swift-corelibs-libdispatch/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-corelibs-libdispatch-${PV}.tar.gz
	https://github.com/swiftlang/swift-corelibs-xctest/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-corelibs-xctest-${PV}.tar.gz
	https://github.com/swiftlang/swift-docc-render-artifact/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-docc-render-artifact-${PV}.tar.gz
	https://github.com/swiftlang/swift-docc-symbolkit/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-docc-symbolkit-${PV}.tar.gz
	https://github.com/swiftlang/swift-docc/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-docc-${PV}.tar.gz
	https://github.com/swiftlang/swift-driver/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-driver-${PV}.tar.gz
	https://github.com/swiftlang/swift-experimental-string-processing/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-experimental-string-processing-${PV}.tar.gz
	https://github.com/swiftlang/swift-format/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-format-${PV}.tar.gz
	https://github.com/swiftlang/swift-foundation-icu/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-foundation-icu-${PV}.tar.gz
	https://github.com/swiftlang/swift-foundation/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-foundation-${PV}.tar.gz
	https://github.com/swiftlang/swift-installer-scripts/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-installer-scripts-${PV}.tar.gz
	https://github.com/swiftlang/swift-integration-tests/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-integration-tests-${PV}.tar.gz
	https://github.com/swiftlang/swift-llbuild/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-llbuild-${PV}.tar.gz
	https://github.com/swiftlang/swift-llvm-bindings/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-llvm-bindings-${PV}.tar.gz
	https://github.com/swiftlang/swift-lmdb/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-lmdb-${PV}.tar.gz
	https://github.com/swiftlang/swift-markdown/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-markdown-${PV}.tar.gz
	https://github.com/swiftlang/swift-package-manager/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-package-manager-${PV}.tar.gz
	https://github.com/swiftlang/swift-stress-tester/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-stress-tester-${PV}.tar.gz
	https://github.com/swiftlang/swift-subprocess/archive/refs/tags/${MY_SUBPROCESS_PV}.tar.gz -> swift-subprocess-${MY_SUBPROCESS_PV}.tar.gz
	https://github.com/swiftlang/swift-syntax/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-syntax-${PV}.tar.gz
	https://github.com/swiftlang/swift-testing/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-testing-${PV}.tar.gz
	https://github.com/swiftlang/swift-toolchain-sqlite/archive/refs/tags/${MY_TOOLCHAIN_SQLITE_PV}.tar.gz -> swift-toolchain-sqlite-${MY_TOOLCHAIN_SQLITE_PV}.tar.gz
	https://github.com/swiftlang/swift-tools-protocols/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-tools-protocols-${PV}.tar.gz
	https://github.com/swiftlang/swift-tools-support-core/archive/refs/tags/${P}-RELEASE.tar.gz -> swift-tools-support-core-${PV}.tar.gz
	https://github.com/swiftlang/swift/archive/refs/tags/${P}-RELEASE.tar.gz -> ${P}.tar.gz
"

PATCHES=(
	"${FILESDIR}/${PN}-6.4-accept-any-pkgversion.patch"
	"${FILESDIR}/${PN}-6.2-backtracing-noexecstack.patch"
	"${FILESDIR}/${PN}-6.4-build-_swiftcrypto-for-certificates.patch"
	"${FILESDIR}/${PN}-6.2-disable-libdispatch-werror.patch"
	"${FILESDIR}/${PN}-6.4-dont-error-on-memberimportvisibility.patch"
	"${FILESDIR}/${PN}-6.3-fix-issues-caused-by-build-system-updates.patch"
	"${FILESDIR}/${PN}-6.3-link-ncurses-tinfo.patch"
	"${FILESDIR}/${PN}-6.2-link-with-lld.patch"
	"${FILESDIR}/${PN}-6.1-remove-linux-scc_h.patch"
	"${FILESDIR}/${PN}-6.4-respect-c-cxx-flags.patch"
)

S="${WORKDIR}"
LICENSE="Apache-2.0"
SLOT="$(ver_cut 1)/$(ver_cut 2)"
KEYWORDS="~amd64"
IUSE="libcxx"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"

RESTRICT="strip"

RDEPEND="
	${PYTHON_DEPS}
	!~dev-lang/swift-5.10.1:0
	>=app-arch/zstd-1.5
	>=app-eselect/eselect-swift-1.0-r1
	>=dev-db/sqlite-3
	>=dev-libs/icu-69
	>=dev-libs/libedit-20221030
	>=dev-libs/libxml2-2.11.5
	>=net-misc/curl-8.9.1
	>=sys-libs/ncurses-6
	>=virtual/zlib-1.3.1:=
	dev-lang/python
	$(llvm_gen_dep 'llvm-core/lld:${LLVM_SLOT}=')
	libcxx? ( $(llvm_gen_dep '=llvm-runtimes/libcxx-${LLVM_SLOT}*') )
"

# Adapted from `llvm-r2.eclass`'s `llvm_gen_dep` to output conditional
# dependency alocks, which isn't currently supported. If llvm-r2 or a future
# eclass introduces `llvm_gen_cond_dep`, this definition should be dropped in
# favor of that.
#
# Used to conditionally depend on GCC <16 for LLVM_SLOT <22; see `src_configure`
# for more.
_swift_llvm_gen_cond_dep() {
	debug-print-function ${FUNCNAME} "$@"

	[[ $# -ge 2 ]] || die "Usage: ${FUNCNAME} <dependency> <slot>..."

	local dep=${1}
	shift

	local slot
	for slot in "${_LLVM_SLOTS[@]}"; do
		for match in $*; do
			if [[ "$slot" == "${match}" ]]; then
				echo "llvm_slot_${slot}? ( ${dep//\$\{LLVM_SLOT\}/${slot}} )"
			fi
		done
	done
}

BDEPEND="
	${PYTHON_DEPS}
	>=dev-build/cmake-3.30.2
	>=dev-build/ninja-1.13.1
	>=dev-db/sqlite-3
	>=dev-libs/icu-69
	>=dev-libs/libedit-20221030
	>=dev-libs/libxml2-2.11.5
	>=dev-util/patchelf-0.18
	>=dev-vcs/git-2.39
	>=sys-apps/coreutils-9
	>=sys-devel/gcc-11
	>=sys-libs/ncurses-6
	>=virtual/zlib-1.3.1:=
	|| (
		dev-lang/swift
		dev-lang/swift-bootstrap
	)
	$(llvm_gen_dep '
		llvm-core/clang:${LLVM_SLOT}=
		llvm-core/lld:${LLVM_SLOT}=
	')
	libcxx? ( $(llvm_gen_dep '=llvm-runtimes/libcxx-${LLVM_SLOT}*') )
	!libcxx? ( $(_swift_llvm_gen_cond_dep '<sys-devel/gcc-16' {17..21}) )
	dev-lang/python
	$(python_gen_cond_dep 'dev-python/setuptools[${PYTHON_USEDEP}]')
"

SWIFT_BUILD_PRESETS_INI_PATH="${S}/gentoo-build-presets.ini"
SWIFT_BUILD_PRESET='gentoo'
PKG_PREINST_SWIFT_INTENTIONALLY_SET='true'

# Adapted from `flag-o-matic.eclass`'s `raw-ldflags`: turns GCC-style flags
# (`-Wl,-foo`) into Clang-style flags (`-Xlinker -foo`).
clang-ldflags() {
	local flag input="$@"
	[[ -z ${input} ]] && input=${LDFLAGS}
	set --
	for flag in ${input//,/ } ; do
		case ${flag} in
			-Wl) ;;
			*) set -- "$@" "-Xlinker ${flag}" ;;
		esac
	done
	echo "$@"
}

pkg_setup() {
	# Sets `${EPYTHON}` according to `PYTHON_SINGLE_TARGET`, sets up
	# `${T}/${EPYTHON}` with that version, and adds it to the `PATH`.
	python_setup

	# Sets up `PATH` to point to the appropriate LLVM toolchain, and ensure
	# we're using the toolchain for compilation.
	llvm-r2_pkg_setup
}

src_unpack() {
	default

	pushd "${S}" > /dev/null || die

	# The Swift project expects a specific directory structure that we
	# have to match.
	local directory newname
	for directory in *; do
		newname="${directory}"

		# For most directories, it's enough to trim the version number
		# at the end.
		if
			[[ "${newname}" =~ "-swift-${PV}-RELEASE"$ ]] || \
			[[ "${newname}" =~ -([0-9]+.)*[0-9]+$ ]]
		then
			newname="${newname::-${#BASH_REMATCH[0]}}"
		fi

		if [[ "${newname}" != "${directory}" ]]; then
			mv -v "${directory}" "${newname}" || die
		fi
	done

	# Some one-off fixups:
	mv -v 'swift-cmark' 'cmark' || die
	mv -v 'swift-llbuild' 'llbuild' || die
	mv -v 'swift-package-manager' 'swiftpm' || die

	popd > /dev/null || die
}

src_configure() {
	CC="$(type -P clang)"
	CXX="$(type -P clang++)"
	LD="$(type -P ld.lld)"

	# Swift builds with CMake, which picks up `LDFLAGS` from the environment and
	# populates `CMAKE_EXE_LINKER_FLAGS` with them. `LDFLAGS` are typically
	# given as GCC-style flags (`-Wlinker,foo`), which Clang understands;
	# unfortunately, CMake passes these flags to all compilers under the
	# assumption they support the same syntax, but `swiftc` _only_ understands
	# Clang-style flags (`-Xlinker -foo`). In order to pass `LDFLAGS` in, we
	# have to turn them into a format that `swiftc` will understand.
	#
	# We can do this because we know we're compiling with Clang specifically.
	export LDFLAGS="$(clang-ldflags)"

	# Extend the 'gentoo' build preset with user-specified flags and flags for
	# libc++ systems.
	cp "${FILESDIR}/${PN}-6.4-gentoo.ini" "${SWIFT_BUILD_PRESETS_INI_PATH}" || die
	local extra_build_flags=()

	# Setting `-j<n>`/`--jobs=<n>` in MAKEOPTS needs to be manually exposed to
	# the Swift build system.
	if [[ -n "${MAKEOPTS}" ]]; then
		local num_jobs make_opts=( $(getopt -qu -o 'j:' -l 'jobs:' -- ${MAKEOPTS}) )
		while [[ "${#make_opts[@]}" -gt 1 ]]; do
			case "${make_opts[0]}" in
				-j | --jobs )
					num_jobs="${make_opts[1]}"
					make_opts=("${make_opts[@]:2}") ;;
				-- ) break ;;
				* ) make_opts=("${make_opts[@]:1}") ;;
			esac
		done

		if [[ -n "${num_jobs}" ]]; then
			extra_build_flags+=(--jobs="${num_jobs}")
		fi
	fi

	if use libcxx; then
		extra_build_flags+=(
			--libcxx
			--extra-cmake-options=-DCLANG_DEFAULT_CXX_STDLIB=libc++
		)
	elif [[ "${LLVM_SLOT}" -ge 22 ]]; then
		# While `__COUNTER__` is being standardized, Clang 22 considers it a C2Y
		# extension, and produces compilation errors by default. The semantics
		# haven't changed, so these can be downgraded to warnings.
		append-cxxflags '-Wno-error=c2y-extensions'
	else
		# Swift is going to be building against GCC's libstdc++ using Clang, and
		# GCC 16 libstdc++ headers can only be parsed by Clang 22 and later.
		# Swift's LLVM will automatically pick up on the latest headers on disk,
		# so we need to point Clang to a specific GCC install dir if GCC 16 or
		# later are installed.
		#
		# Adapted from `toolchain-func.eclass`'s `_gcc_install_dir`.
		local gcc_install_dir="$(LC_ALL=C gcc -print-search-dirs 2>/dev/null \
			| awk '$1=="install:" {print $2}')" \
			|| die "Failed to get GCC install dir"

		if [[ "$(basename "${gcc_install_dir}")" -ge 16 ]]; then
			local base="$(dirname "${gcc_install_dir}")"

			gcc_install_dir=""
			while read -r -d '' dir; do
				if [[ "$(basename "${dir}")" -lt 16 ]]; then
					gcc_install_dir="${dir}"
					break
				fi
			done < <(find "${base}" -mindepth 1 -maxdepth 1 -print0 | sort -rVz) \
				|| die "Failed to find GCC install dirs"
		fi

		[[ -n "${gcc_install_dir}" ]] || die "Failed to find GCC <16 install dir"
		append-cxxflags "--gcc-install-dir=${gcc_install_dir}"
	fi

	extra_build_flags+=(${SWIFT_EXTRA_BUILD_FLAGS})

	local orig_preset="${SWIFT_BUILD_PRESET}"
	local preset="${orig_preset}"
	local n=1

	{
		for arg in "${extra_build_flags[@]}"; do
			local next="${orig_preset},${n}"
			printf '[preset: %s]\n' "${next}"
			printf 'mixin-preset=%s\n' "${preset}"
			echo "${arg#--}"
			preset="${next}"
			n="$((n + 1))"
		done
	} >> "${SWIFT_BUILD_PRESETS_INI_PATH}"

	SWIFT_BUILD_PRESET="${preset}"
}

src_compile() {
	# FileManager.default.homeDirectoryForCurrentUser does not prioritize the
	# value of $HOME over the directory stored in the user database. There is,
	# however, the environment variable CFFIXED_USER_HOME which acts as an
	# override. To prevent SwiftPM trying to write to ~portage/.swiftpm during
	# the build and triggering a sandbox violation, set it here.
	# See https://github.com/swiftlang/swift-foundation/blob/749a17d9220883db1237d09143160e06a9b64b66/Sources/FoundationEssentials/String/String%2BPath.swift#L390-L407.
	local -x CFFIXED_USER_HOME="$HOME"

	# Versions of Swift 6.0 and later require an existing Swift compiler to
	# bootstrap from. We can use any version from 5.10.1 and on.
	local swift_version="$(eselect swift show | tail -n1 | xargs)"
	if [[ "${swift_version}" != swift-* ]]; then
		# Swift may be unset; we can use the latest available.
		swift_version="$(eselect swift show --latest | tail -n1 | xargs)"
	fi
	[[ "${swift_version}" == swift-* ]] || die "No Swift version found for bootstrapping."

	local original_path="${PATH}"
	export PATH="/usr/lib64/${swift_version}/usr/bin:${original_path}"
	"${S}/swift/utils/build-script" \
		--preset-file="${S}/swift/utils/build-presets.ini" \
		--preset-file="${SWIFT_BUILD_PRESETS_INI_PATH}" \
		--preset="${SWIFT_BUILD_PRESET}" \
		install_destdir="${S}/${P}" \
		installable_package="" \
		|| die

	export PATH="${original_path}"
}

src_install() {
	# `libTesting` as built has its RPATH set to the absolute path to its
	# containing dir, which is in the build sandbox. This directory won't exist
	# after installation, and is the same as '$ORIGIN'.
	patchelf --set-rpath '$ORIGIN' "${S}/${P}/usr/lib/swift/linux/libTesting.so" || die

	# The Swift build output is intended to be self-contained, and is
	# _significantly_ easier to leave as-is than attempt to splat onto the
	# filesystem; we'll install the output versioned into `/usr/$(get_libdir)`
	# and expose the relevant binaries via linking.
	local dest_dir="/usr/$(get_libdir)/${P}"
	mkdir -p "${ED}/${dest_dir}" \
		&& cp -pPR "${S}/${P}/." "${ED}/${dest_dir}" \
		|| die

	# Swift ships with its own `clang`, `lldb`, etc.; we don't want these to be
	# exposed externally, so we'll just symlink Swift-specific binaries into
	# `/usr/bin`. (The majority of executables don't need to be exposed as
	# `swift <command>` calls `swift-<command>` directly.)
	local bin
	for bin in swift swiftc sourcekit-lsp; do
		# We only install versioned symlinks; non-versioned links are maanged
		# via `eselect swift`.
		dosym -r "${dest_dir}/usr/bin/${bin}" "/usr/bin/${bin}-${PV}"
	done
}

pkg_preinst() {
	# After installation, we ideally want the system to have the latest Swift
	# version set -- but if the system already has a Swift version set and it
	# isn't the latest version, that's likely an intentional decision that we
	# don't want to override.
	local current_swift_version="$(eselect swift show | tail -n1 | xargs)"
	local latest_swift_version="$(eselect swift show --latest | tail -n1 | xargs)"
	[[ "${current_swift_version}" == '(unset)' ]] \
		|| [[ "${current_swift_version}" == "${latest_swift_version}" ]] \
		&& PKG_PREINST_SWIFT_INTENTIONALLY_SET='false'
}

pkg_postinst() {
	# If the system doesn't have Swift intentionally set to an older version, we
	# can update to the latest.
	if [[ "${PKG_PREINST_SWIFT_INTENTIONALLY_SET}" == 'false' ]]; then
		eselect swift update
	fi

	# We also want to provide a stable directory which matches our SLOT to avoid
	# revdep breakages, as patch updates use the same SLOT but otherwise move
	# the install location on disk.
	#
	# See https://bugs.gentoo.org/957730
	#
	# We do this in `pkg_postinst` instead of calling `dosym` in `src_install`
	# because when upgrading from a major version to a patch version, the major
	# version is still on disk while the patch version is being installed, so
	# the existing directory is in use and the symlink fails to install.
	local major_ver="$(ver_cut 1-2)"
	if [[ "${PV}" != "${major_ver}" ]]; then
		local libdir="${EROOT}/usr/$(get_libdir)"
		ln -fsT "${libdir}/${P}" "${libdir}/${PN}-${major_ver}" || die
	fi
}

pkg_postrm() {
	# We don't want to leave behind symlinks pointing to this Swift version on
	# removal.
	local current_swift_version="$(eselect swift show | tail -n1 | xargs)"
	if [[ "${current_swift_version}" == "${P}" ]]; then
		eselect swift update
	fi

	# If we installed a SLOT symlink, we also want to remove it here.
	local major_ver="$(ver_cut 1-2)"
	local link="${EROOT}/usr/$(get_libdir)/${PN}-${major_ver}"
	if [[ -L "${link}" && "${PV}" != "${major_ver}" ]]; then
		rm -f "${link}"
	fi
}
