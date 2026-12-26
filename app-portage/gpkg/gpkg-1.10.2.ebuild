# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	adler2@2.0.1
	aho-corasick@1.1.4
	anyhow@1.0.105
	async-trait@0.1.92
	autocfg@1.5.0
	bitflags@1.3.2
	bitflags@2.13.2
	block2@0.6.2
	block@0.1.6
	bumpalo@3.20.2
	bytemuck@1.25.0
	byteorder@1.5.0
	bytes@1.11.1
	cairo-rs@0.21.5
	cairo-sys-rs@0.21.5
	cc@1.15.0
	cfg-expr@0.20.6
	cfg-if@1.0.4
	color_quant@1.1.0
	crc32fast@1.5.0
	deranged@0.5.8
	diff@0.1.13
	directories@5.0.1
	dirs-sys@0.4.1
	dispatch2@0.3.0
	endi@1.1.1
	equivalent@1.0.2
	errno@0.3.14
	fastrand@2.3.0
	fdeflate@0.3.7
	field-offset@0.3.6
	find-msvc-tools@0.1.18
	flate2@1.1.9
	foldhash@0.1.5
	futures-channel@0.3.32
	futures-core@0.3.34
	futures-executor@0.3.32
	futures-io@0.3.34
	futures-lite@2.7.0
	futures-macro@0.3.32
	futures-task@0.3.32
	futures-util@0.3.32
	gdk-pixbuf-sys@0.21.5
	gdk-pixbuf@0.21.5
	gdk4-sys@0.10.3
	gdk4@0.10.3
	getrandom@0.2.17
	getrandom@0.4.1
	gettext-rs@0.9.0
	gettext-sys@0.27.1
	gio-sys@0.21.5
	gio@0.21.5
	glib-build-tools@0.21.0
	glib-macros@0.21.5
	glib-sys@0.21.5
	glib@0.21.5
	gobject-sys@0.21.5
	graphene-rs@0.21.5
	graphene-sys@0.21.5
	gsk4-sys@0.10.3
	gsk4@0.10.3
	gtk4-macros@0.10.3
	gtk4-sys@0.10.3
	gtk4@0.10.3
	hashbrown@0.15.5
	hashbrown@0.16.1
	heck@0.5.0
	hex@0.4.3
	id-arena@2.3.0
	image@0.24.9
	indexmap@2.13.0
	inotify-sys@0.1.8
	inotify@0.11.5
	io-lifetimes@2.0.4
	itoa@1.0.17
	jiff-core@1.1.1
	jiff-static@1.1.1
	jiff@1.1.1
	js-sys@0.3.89
	kqueue-sys@1.1.2
	kqueue@1.2.1
	lazy_static@1.5.0
	leb128fmt@0.1.0
	libadwaita-sys@0.8.1
	libadwaita@0.8.1
	libc@0.2.192
	libredox@0.1.12
	linux-raw-sys@0.12.1
	locale_config@0.3.0
	log@0.4.29
	mac-notification-sys@0.6.16
	malloc_buf@0.0.6
	matchers@0.2.0
	memchr@2.8.0
	memoffset@0.9.1
	minimal-lexical@0.2.1
	miniz_oxide@0.8.9
	mio@1.2.6
	nom@7.1.3
	notify-rust@4.19.1
	notify-types@2.3.1
	notify@9.0.1
	nu-ansi-term@0.50.3
	num-conv@0.2.0
	num-traits@0.2.19
	objc-foundation@0.1.1
	objc2-core-foundation@0.3.2
	objc2-core-services@0.3.2
	objc2-encode@4.1.0
	objc2-foundation@0.3.2
	objc2@0.6.3
	objc@0.2.7
	objc_id@0.1.1
	once_cell@1.21.3
	option-ext@0.2.0
	ordered-stream@0.2.0
	pango-sys@0.21.5
	pango@0.21.5
	parking@2.2.1
	pin-project-lite@0.2.16
	pkg-config@0.3.32
	png@0.17.16
	portable-atomic-util@0.2.8
	portable-atomic@1.15.0
	powerfmt@0.2.0
	pretty_assertions@1.4.1
	prettyplease@0.2.37
	proc-macro-crate@3.4.0
	proc-macro2@1.0.106
	quote@1.0.44
	r-efi@5.3.0
	redox_users@0.4.6
	regex-automata@0.4.14
	regex-syntax@0.8.9
	regex@1.12.3
	roxmltree@0.20.0
	rustc_version@0.4.1
	rustix@1.1.7
	rustversion@1.0.22
	same-file@1.0.6
	semver@1.0.27
	serde@1.0.228
	serde_core@1.0.228
	serde_derive@1.0.228
	serde_json@1.0.157
	serde_repr@0.1.20
	serde_spanned@0.6.9
	serde_spanned@1.0.4
	sharded-slab@0.1.7
	shlex@2.0.1
	signal-hook-registry@1.4.8
	simd-adler32@0.3.8
	slab@0.4.12
	smallvec@1.15.1
	socket2@0.6.7
	soup3-sys@0.8.0
	soup3@0.8.0
	sourceview5-sys@0.10.1
	sourceview5@0.10.0
	syn@2.0.117
	syn@3.0.10
	system-deps@7.0.7
	target-lexicon@0.13.3
	tauri-winrt-notification@0.8.1
	temp-dir@0.1.16
	tempfile@3.26.0
	thiserror-impl@1.0.69
	thiserror-impl@2.0.18
	thiserror@1.0.69
	thiserror@2.0.18
	thread_local@1.1.9
	time-core@0.1.8
	time@0.3.47
	tokio-macros@2.7.2
	tokio@1.55.0
	toml@0.8.23
	toml@0.9.12+spec-1.1.0
	toml_datetime@0.6.11
	toml_datetime@0.7.5+spec-1.1.0
	toml_edit@0.22.27
	toml_edit@0.23.10+spec-1.0.0
	toml_parser@1.0.9+spec-1.1.0
	toml_write@0.1.2
	toml_writer@1.0.6+spec-1.1.0
	tracing-attributes@0.1.31
	tracing-core@0.1.36
	tracing-log@0.2.0
	tracing-subscriber@0.3.22
	tracing@0.1.44
	uds_windows@1.1.0
	unicode-ident@1.0.24
	unicode-xid@0.2.6
	uuid@1.21.0
	valuable@0.1.1
	version-compare@0.2.1
	vte4-sys@0.9.0
	vte4@0.9.0
	walkdir@2.5.0
	wasi@0.11.1+wasi-snapshot-preview1
	wasip2@1.0.2+wasi-0.2.9
	wasip3@0.4.0+wasi-0.3.0-rc-2026-01-06
	wasm-bindgen-macro-support@0.2.112
	wasm-bindgen-macro@0.2.112
	wasm-bindgen-shared@0.2.112
	wasm-bindgen@0.2.112
	wasm-encoder@0.244.0
	wasm-metadata@0.244.0
	wasmparser@0.244.0
	winapi-i686-pc-windows-gnu@0.4.0
	winapi-util@0.1.11
	winapi-x86_64-pc-windows-gnu@0.4.0
	winapi@0.3.9
	windows-collections@0.3.2
	windows-core@0.62.2
	windows-future@0.3.2
	windows-implement@0.60.2
	windows-interface@0.59.3
	windows-link@0.101.0
	windows-link@0.2.1
	windows-numerics@0.3.1
	windows-result@0.4.1
	windows-strings@0.5.1
	windows-sys@0.101.0
	windows-sys@0.48.0
	windows-sys@0.61.2
	windows-targets@0.48.5
	windows-threading@0.2.1
	windows-version@0.1.7
	windows@0.62.2
	windows_aarch64_gnullvm@0.48.5
	windows_aarch64_msvc@0.48.5
	windows_i686_gnu@0.48.5
	windows_i686_msvc@0.48.5
	windows_x86_64_gnu@0.48.5
	windows_x86_64_gnullvm@0.48.5
	windows_x86_64_msvc@0.48.5
	winnow@0.7.14
	winnow@1.0.5
	wit-bindgen-core@0.51.0
	wit-bindgen-rust-macro@0.51.0
	wit-bindgen-rust@0.51.0
	wit-bindgen@0.51.0
	wit-component@0.244.0
	wit-parser@0.244.0
	xxhash-rust@0.8.21
	yansi@1.0.1
	zbus@6.8.0
	zbus_macros@6.8.0
	zbus_utils@6.2.0
	zcheapstr@1.4.0
	zmij@1.0.21
	zocket@0.2.1
	zoter@0.3.0
	zruntime@0.2.5
"

RUST_MIN_VER="1.91.0"

inherit cargo desktop systemd xdg-utils

DESCRIPTION="Graphical package manager for Gentoo Linux (Portage frontend)"
HOMEPAGE="https://codeberg.org/NoBodyZ/gpkg"
SRC_URI="
	https://codeberg.org/NoBodyZ/gpkg/archive/v${PV}.tar.gz -> ${P}.tar.gz
	${CARGO_CRATE_URIS}
"

S="${WORKDIR}/gpkg"

LICENSE="GPL-2"
# Dependent crate licenses
LICENSE+=" Apache-2.0 Apache-2.0-with-LLVM-exceptions Boost-1.0 CC0-1.0 ISC MIT MPL-2.0 Unicode-3.0 ZLIB"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+sourceview +vte btrfs dracut appindicator grub2 gsnapper kerneltools limine refind systemd systemd-boot"
REQUIRED_USE="
	kerneltools? ( ^^ ( limine grub2 systemd-boot refind ) )
	btrfs? ( kerneltools )
	dracut? ( kerneltools )
	limine? ( kerneltools )
	grub2? ( kerneltools )
	gsnapper? ( btrfs )
	systemd-boot? ( kerneltools )
	refind? ( kerneltools )
"

DEPEND="
	>=gui-libs/gtk-4.12:4
	>=gui-libs/libadwaita-1.4:1
	>=dev-libs/glib-2.76:2
	sys-apps/dbus
	media-libs/graphene
	x11-libs/cairo
	x11-libs/pango
	x11-libs/gdk-pixbuf:2
	>=net-libs/libsoup-3.0:3.0[ssl]
	sys-devel/gettext
	vte? ( >=gui-libs/vte-0.74:2.91-gtk4 )
	sourceview? ( >=gui-libs/gtksourceview-5.10:5 )
"
RDEPEND="
	${DEPEND}
	sys-apps/portage
	app-portage/gentoolkit
	app-portage/eix
	sys-auth/polkit
	kerneltools? (
		|| ( sys-apps/systemd sys-apps/systemd-utils[kernel-install] )
		sys-kernel/linux-firmware
	)
	dracut? ( sys-kernel/dracut )
	btrfs? ( app-backup/snapper )
	gsnapper? ( app-backup/gsnapper )
	appindicator? ( gnome-extra/gnome-shell-extension-appindicator )
"
BDEPEND="
	virtual/pkgconfig
"

QA_FLAGS_IGNORED="
	usr/bin/gpkg
	usr/bin/gpkg-daemon
"

src_configure() {
	local myfeatures=(
		$(usev vte)
		$(usev sourceview)
		$(usev kerneltools)
		$(usev limine)
		$(usev grub2)
		$(usev systemd-boot)
		$(usev refind)
		$(usev btrfs)
		$(usev dracut)
		$(usev gsnapper)
	)
	cargo_src_configure
}

src_compile() {
	cargo_src_compile
}

src_test() {
	cargo_src_test
}

src_install() {
	# Install binaries from workspace build (cargo_src_compile already built
	# everything with correct per-crate feature resolution; cargo install
	# would fail because gpkg-daemon doesn't define the GUI features).
	# cargo.eclass honors USE=debug: target/debug/ when debug is set,
	# target/release/ otherwise, see bug 975866.
	dobin "$(cargo_target_dir)/"gpkg{,-daemon}

	# D-Bus system bus configuration
	insinto /etc/dbus-1/system.d
	doins data/dbus/org.gentoo.PkgMngt.conf

	# D-Bus service activation file
	insinto /usr/share/dbus-1/system-services
	doins data/dbus/org.gentoo.PkgMngt.service

	# Polkit authorization policies
	insinto /usr/share/polkit-1/actions
	doins data/polkit/org.gentoo.pkgmngt.policy

	# Desktop file
	domenu data/org.gentoo.PkgMngt.desktop

	# Icons: all sizes (PNG) + scalable SVGs + systray status icons
	insinto /usr/share/icons
	doins -r data/icons/hicolor

	# AppStream metainfo
	insinto /usr/share/metainfo
	doins data/org.gentoo.PkgMngt.metainfo.xml

	# CSS stylesheet
	insinto /usr/share/gpkg
	doins data/style/style.css

	# Locale
	local lang
	for lang in bg de es fr it ja pt_BR ru zh_CN; do
		insinto "/usr/share/locale/${lang}/LC_MESSAGES"
		newins "po/${lang}.mo" gpkg.mo
	done

	# Kernel tools (USE=kerneltools)
	if use kerneltools; then
		exeinto /usr/lib/kernel
		doexe data/kernel/scripts/compile-kernel.sh

		exeinto /usr/lib/kernel/install.d
		use limine && doexe data/kernel/hooks/95-limine-gentoo.install

		# Portage hooks: the bashrc wrapper sources bashrc.d/*.sh. /etc is
		# protected, so a bashrc of the user is never overwritten.
		insinto /etc/portage
		newins data/kernel/hooks/bashrc-wrapper bashrc
		insinto /etc/portage/bashrc.d
		newins data/kernel/hooks/portage-bashrc 50-gpkg-kernel.sh

		# 05 is sourced before 50: it defines the phase functions that call
		# the snapshot hook and the kernel hook.
		if use btrfs; then
			newins data/kernel/hooks/portage-snapper 05-btrfs-snapshot.sh
			# Bootable snapshot entries in limine.conf
			use limine && newbin data/kernel/scripts/limine-snapshots.sh limine-snapshots
		fi

		insinto /etc/kernel
		doins data/kernel/configs/auto-compile.conf
		doins data/kernel/configs/default-type

		keepdir /var/log/kernel-compile
	fi

	# Systemd service unit
	if use systemd; then
		systemd_dounit systemd/gpkg-daemon.service
	fi

	# OpenRC init script and config
	newinitd "${FILESDIR}"/gpkg-daemon.initd gpkg-daemon
	newconfd "${FILESDIR}"/gpkg-daemon.confd gpkg-daemon

	# Documentation
	dodoc README.md
}

pkg_postinst() {
	xdg_icon_cache_update
	xdg_desktop_database_update

	elog ""
	elog "To start the gpkg daemon:"
	elog ""
	if use systemd; then
		elog "  systemctl enable --now gpkg-daemon"
	else
		elog "  rc-update add gpkg-daemon default"
		elog "  rc-service gpkg-daemon start"
	fi
	elog ""
	elog "Then launch the GUI:  gpkg"
	elog ""
	elog "The console tab works without the daemon."
	elog "All other tabs require a running gpkg-daemon."
	elog ""

	if use kerneltools; then
		elog "Kernel tools installed:"
		elog "  - Automatic kernel compilation hooks"
		elog "  - Kernel Conf tab in the GUI"
		use limine && elog "  - Limine bootloader integration"
		use btrfs && elog "  - Btrfs snapshot management"
		elog ""
		elog "To enable auto-compilation, toggle it in the Kernel Conf tab"
		elog "or edit /etc/kernel/auto-compile.conf"
		elog ""
	fi
}

pkg_postrm() {
	xdg_icon_cache_update
	xdg_desktop_database_update
}
