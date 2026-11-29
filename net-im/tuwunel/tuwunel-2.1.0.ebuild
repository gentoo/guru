# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

# check-reqs does not support EAPI 9 (as of 2026-11-26).
EAPI=8

CRATES=""

declare -A GIT_CRATES=(
	[async-channel]='https://github.com/matrix-construct/async-channel;debb93f14a20fa7c1989042c2f07f53654d75908;async-channel-%commit%'
	[axum-server-dual-protocol]='https://github.com/matrix-construct/axum-server-dual-protocol;76c782fa6f129f83ffdca59e903093e798d4a82f;axum-server-dual-protocol-%commit%'
	[core_affinity]='https://github.com/matrix-construct/core_affinity_rs;ff148c2985cbaff3e6e953d45cda4d7696f38d75;core_affinity_rs-%commit%'
	[event-listener]='https://github.com/matrix-construct/event-listener;f2a3389999cbcb2bdda52dbf5493635a027e7d94;event-listener-%commit%'
	[hyper-util]='https://github.com/matrix-construct/hyper-util;0510e3a3cba7aedd504b4ee0d69fbf41e76a524f;hyper-util-%commit%'
	[jevmalloc-sys]='https://github.com/matrix-construct/jevmalloc;0f6de6abd9d9731a29c2032f54ee5bd40628d849;jevmalloc-%commit%/jevmalloc-sys'
	[jevmalloc]='https://github.com/matrix-construct/jevmalloc;0f6de6abd9d9731a29c2032f54ee5bd40628d849;jevmalloc-%commit%/jevmalloc'
	[resolv-conf]='https://github.com/matrix-construct/resolv-conf;ab5c3e44016bc76b8798ec837a5a9cf9d88bf233;resolv-conf-%commit%'
	[ruma-appservice-api]='https://github.com/matrix-construct/ruma;bfffcf752801584db43b2b8d883d8b3ac4042454;ruma-%commit%/crates/ruma-appservice-api'
	[ruma-client-api]='https://github.com/matrix-construct/ruma;bfffcf752801584db43b2b8d883d8b3ac4042454;ruma-%commit%/crates/ruma-client-api'
	[ruma-common]='https://github.com/matrix-construct/ruma;bfffcf752801584db43b2b8d883d8b3ac4042454;ruma-%commit%/crates/ruma-common'
	[ruma-events]='https://github.com/matrix-construct/ruma;bfffcf752801584db43b2b8d883d8b3ac4042454;ruma-%commit%/crates/ruma-events'
	[ruma-federation-api]='https://github.com/matrix-construct/ruma;bfffcf752801584db43b2b8d883d8b3ac4042454;ruma-%commit%/crates/ruma-federation-api'
	[ruma-identifiers-validation]='https://github.com/matrix-construct/ruma;bfffcf752801584db43b2b8d883d8b3ac4042454;ruma-%commit%/crates/ruma-identifiers-validation'
	[ruma-identity-service-api]='https://github.com/matrix-construct/ruma;bfffcf752801584db43b2b8d883d8b3ac4042454;ruma-%commit%/crates/ruma-identity-service-api'
	[ruma-macros]='https://github.com/matrix-construct/ruma;bfffcf752801584db43b2b8d883d8b3ac4042454;ruma-%commit%/crates/ruma-macros'
	[ruma-push-gateway-api]='https://github.com/matrix-construct/ruma;bfffcf752801584db43b2b8d883d8b3ac4042454;ruma-%commit%/crates/ruma-push-gateway-api'
	[ruma-signatures]='https://github.com/matrix-construct/ruma;bfffcf752801584db43b2b8d883d8b3ac4042454;ruma-%commit%/crates/ruma-signatures'
	[ruma]='https://github.com/matrix-construct/ruma;bfffcf752801584db43b2b8d883d8b3ac4042454;ruma-%commit%/crates/ruma'
	[rust-librocksdb-sys]='https://github.com/matrix-construct/rust-rocksdb;24dad4d15b47d932b9f060c1b9520c0d1e6b1fe5;rust-rocksdb-%commit%/librocksdb-sys'
	[rust-rocksdb]='https://github.com/matrix-construct/rust-rocksdb;24dad4d15b47d932b9f060c1b9520c0d1e6b1fe5;rust-rocksdb-%commit%'
	[rustls-platform-verifier-android]='https://github.com/matrix-construct/rustls-platform-verifier;c68093b6ac7d739e6b3aefb809c646a5e0210306;rustls-platform-verifier-%commit%/android-release-support'
	[rustls-platform-verifier]='https://github.com/matrix-construct/rustls-platform-verifier;c68093b6ac7d739e6b3aefb809c646a5e0210306;rustls-platform-verifier-%commit%/rustls-platform-verifier'
	[rustyline-async]='https://github.com/matrix-construct/rustyline-async;879968ba99c2558ae234fd67a057b7ea6f761fd3;rustyline-async-%commit%'
	[synapse-admin-api]='https://github.com/matrix-construct/synapse-admin-api;8ea103cf3298f0d85b3fade5348f75c0bebe44a4;synapse-admin-api-%commit%'
)

LLVM_COMPAT=( 21 22 23 )
# grep rust-version Cargo.toml
RUST_MIN_VER="1.95.0"

inherit check-reqs cargo llvm-r2 linux-info

DESCRIPTION="High Performance Matrix Homeserver in Rust!"
HOMEPAGE="
	https://tuwunel.chat
	https://github.com/matrix-construct/tuwunel
"

# Copy this from the GIT_CRATES[rust-rocksdb] entry.
RUST_ROCKSB_GIT_COMMIT=24dad4d15b47d932b9f060c1b9520c0d1e6b1fe5
# cat flake.lock | jq '.nodes.rocksdb.locked.rev'
ROCKSDB_GIT_COMMIT=d8a89161c6a53e79d61694289d2b78be36e6ca12

SRC_URI="
	${CARGO_CRATE_URIS}
	https://github.com/matrix-construct/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	https://github.com/gentoo-crate-dist/${PN}/releases/download/v${PV}/${P}-crates.tar.xz
	https://github.com/matrix-construct/rocksdb/archive/${ROCKSDB_GIT_COMMIT}.tar.gz
	-> rocksdb-${ROCKSDB_GIT_COMMIT}.tar.gz
"

# The repository's root directory is a "workspace root".
# It's easier and less error prone to work in src/main.
S="${WORKDIR}/${P}/src/main"

LICENSE="Apache-2.0"
# Dependent crate licenses
LICENSE+="
	0BSD Apache-2.0 BSD-2 BSD BlueOak-1.0.0 CDLA-Permissive-2.0 ISC MIT
	MPL-2.0 Unicode-3.0 Unlicense ZLIB
"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="gzip zstd lz4 bzip2 systemd brotli ldap io-uring sentry test"
RESTRICT="!test? ( test )"

# bzip2 looks difficult to un-bundle:
#   https://wiki.gentoo.org/wiki/Project:Rust/sys_crates#bzip2-sys
# lz4 cannot be un-bundled:
#   https://wiki.gentoo.org/wiki/Writing_Rust_ebuilds#Unbundling_C_libraries
COMMON_DEPEND="
	io-uring? ( sys-libs/liburing:= )
	dev-libs/jemalloc:=
	app-arch/snappy:=
	zstd? (
		app-arch/zstd:=
	)
"
RDEPEND="
	${COMMON_DEPEND}
	acct-user/tuwunel
	app-misc/ca-certificates
"
# clang needed for bindgen
DEPEND="
	${COMMON_DEPEND}
	$(llvm_gen_dep '
		llvm-core/clang:${LLVM_SLOT}
		llvm-core/llvm:${LLVM_SLOT}
	')
"

# Required for pkg-config crate:
#   https://wiki.gentoo.org/wiki/Writing_Rust_ebuilds#pkg-config_crate
BDEPEND="
	${COMMON_DEPEND}
	virtual/pkgconfig
"

# rust does not use *FLAGS from make.conf, silence portage warning
# update with proper path to binaries this crate installs, omit leading /
QA_FLAGS_IGNORED="usr/bin/${PN}"

DOCS=( ../../{README,RELEASE,CONTRIBUTING,CODE_OF_CONDUCT}.md )

# Building the tests uses an excessive amount of disk space.
CHECKREQS_DISK_BUILD="40G"

pkg_pretend() {
	use test && check-reqs_pkg_pretend
}

pkg_setup() {
	use test && check-reqs_pkg_setup

	CONFIG_CHECK=""

	# IO-Uring requires kernel support.
	if use io-uring; then
		CONFIG_CHECK+=" ~IO_URING"
		ERROR_IO_URING="${P} requires io-uring in-kernel support."
	fi

	if [[ -n ${CONFIG_CHECK} ]]; then
		linux-info_pkg_setup
	fi

	llvm-r2_pkg_setup
	rust_pkg_setup
}

src_prepare() {
	# See https://bugs.gentoo.org/977089

	# Get a list of patched crates from the project's Cargo.toml:
	patched_crates=$(
		grep '^\[patch\.' "${WORKDIR}"/"${P}"/Cargo.toml \
			| cut --delimiter='.' --fields=3 \
			| tr --delete ']'
	)

	for patched_crate in ${patched_crates}; do
		# Retrieve the crate's GIT hash from the GIT_CRATES array:
		local commit_hash=$(
			echo ${GIT_CRATES[${patched_crate}]} \
				| cut --delimiter=';' --fields=2
		)
		# Retrieve the crate's path from the GIT_CRATES array, replacing the
		# '%commit%' placeholder with the GIT hash retrieved above:
		local crate_path=$(
			echo ${GIT_CRATES[${patched_crate}]} \
				| cut --delimiter=';' --fields=3 \
				| sed --expression="s/%commit%/${commit_hash}/g"
		)

		# Add an entry to config.toml, configuring the correct location for
		# retrieving the patched crate.
		echo "" >> "${ECARGO_HOME}/config.toml" || die
		echo "[patch.crates-io.${patched_crate}]" >> "${ECARGO_HOME}/config.toml" || die
		echo "path = \"${WORKDIR}/${crate_path}\"" >> "${ECARGO_HOME}/config.toml" || die
	done

	local rocksdb_path="${WORKDIR}"/rust-rocksdb-${RUST_ROCKSB_GIT_COMMIT}/librocksdb-sys/rocksdb

	rmdir "${rocksdb_path}" || die
	mv "${WORKDIR}"/rocksdb-${ROCKSDB_GIT_COMMIT} "${rocksdb_path}" || die

	# See https://github.com/matrix-construct/tuwunel/issues/650
	eapply "${FILESDIR}/0001-admin_grant_registration-Set-recursion_limit-to-256.patch"

	eapply_user
}

src_configure() {
	# Required for pkg-config crate:
	#   https://wiki.gentoo.org/wiki/Writing_Rust_ebuilds#pkg-config_crate
	export PKG_CONFIG_ALLOW_CROSS=1

	# Required to un-bundle jemalloc:
	#   https://wiki.gentoo.org/wiki/Writing_Rust_ebuilds#Common_-sys_crates
	export JEMALLOC_OVERRIDE="${ESYSROOT}/usr/$(get_libdir)/libjemalloc.so"

	if use zstd; then
		# Required to un-bundle zstd:
		#   https://wiki.gentoo.org/wiki/Project:Rust/sys_crates#zstd-sys
		export ZSTD_SYS_USE_PKG_CONFIG=1
	fi

	# The project maintains their own fork of rocksdb. Because of that,
	# unbundling it is not an option at this point.

	local myfeatures=(
		$(usev brotli brotli_compression)
		$(usev bzip2 bzip2_compression)
		console
		cpu_affinity
		direct_tls
		element_hacks
		email
		gcs_storage
		$(usev gzip gzip_compression)
		$(usev io-uring io_uring)
		jemalloc
		jemalloc_conf
		jwt_login
		$(usev ldap)
		$(usev lz4 lz4_compression)
		markdown
		mas
		media_thumbnail
		oidc
		release_max_log_level
		s3_storage
		# https://github.com/gentoo/guru/commit/c8d7921c761414ee9525ea8f30b8855620b3fb76#r209830230
		$(usev sentry sentry_telemetry)
		synapse_admin
		$(usev systemd)
		url_preview
		$(usev zstd zstd_compression)
		tuwunel-admin/default
		tuwunel-api/default
		tuwunel-api-admin?/default
		tuwunel-api-client/default
		tuwunel-api-federation/default
		tuwunel-api-mas?/default
		tuwunel-api-oidc?/default
		tuwunel-core/default
		tuwunel-database/default
		tuwunel-matrix/default
		tuwunel-router/default
		tuwunel-service/default
	)

	rust_pkg_setup
	cargo_src_configure --no-default-features --offline
}

src_install() {
	cargo_src_install

	keepdir /var/lib/tuwunel
	fowners tuwunel:tuwunel /var/lib/tuwunel
	fperms 750 /var/lib/tuwunel

	keepdir /var/log/tuwunel
	fowners tuwunel:tuwunel /var/log/tuwunel
	fperms 750 /var/log/tuwunel

	insinto /etc/tuwunel
	newins "${WORKDIR}"/"${P}"/tuwunel-example.toml tuwunel.toml

	insinto /etc/logrotate.d
	newins "${FILESDIR}"/tuwunel.logrotate-r2 tuwunel

	newinitd "${FILESDIR}"/tuwunel.init-r1 tuwunel
	newconfd "${FILESDIR}"/tuwunel.conf-r1 tuwunel

	# TODO: Add systemd service.
}

src_test() {
	mkdir -p "${T}/var/lib/tuwunel" || die

	TUWUNEL_DATABASE_PATH="${T}/var/lib/tuwunel" cargo_src_test

}
