# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	ab_glyph@0.2.32
	ab_glyph_rasterizer@0.1.10
	adler2@2.0.1
	ahash@0.8.12
	aho-corasick@1.1.4
	alloca@0.4.0
	android-activity@0.6.0
	android-properties@0.2.2
	anes@0.1.6
	anstyle@1.0.13
	anyhow@1.0.104
	approx@0.5.1
	arboard@3.6.1
	arrayvec@0.7.6
	as-raw-xcb-connection@1.0.1
	async-broadcast@0.7.2
	async-recursion@1.1.1
	async-trait@0.1.89
	atomic-waker@1.1.2
	autocfg@1.5.0
	bindgen@0.72.1
	bit-set@0.8.0
	bit-vec@0.8.0
	bitflags@1.3.2
	bitflags@2.10.0
	block2@0.5.1
	block2@0.6.2
	bumpalo@3.19.1
	bytemuck@1.24.0
	bytemuck_derive@1.10.2
	byteorder-lite@0.1.0
	bytes@1.12.0
	calloop-wayland-source@0.3.0
	calloop-wayland-source@0.4.1
	calloop@0.13.0
	calloop@0.14.3
	cast@0.3.0
	cbindgen@0.29.2
	cc@1.2.52
	cesu8@1.1.0
	cexpr@0.6.0
	cfg-if@1.0.4
	cfg_aliases@0.2.1
	cgl@0.3.2
	ciborium-io@0.2.2
	ciborium-ll@0.2.2
	ciborium@0.2.2
	clang-sys@1.8.1
	clap@4.5.54
	clap_builder@4.5.54
	clap_lex@0.7.7
	clipboard-win@5.4.1
	codespan-reporting@0.12.0
	combine@4.6.7
	concurrent-queue@2.5.0
	const-random-macro@0.1.16
	const-random@0.1.18
	core-foundation-sys@0.8.7
	core-foundation@0.10.1
	core-foundation@0.9.4
	core-graphics-types@0.1.3
	core-graphics@0.23.2
	core_maths@0.1.1
	crc32fast@1.5.0
	criterion-plot@0.8.1
	criterion@0.8.1
	crossbeam-deque@0.8.6
	crossbeam-epoch@0.9.20
	crossbeam-utils@0.8.21
	crunchy@0.2.4
	ctrlc@3.5.1
	cursor-icon@1.2.0
	darling@0.21.3
	darling_core@0.21.3
	darling_macro@0.21.3
	deranged@0.5.8
	diff@0.1.13
	dispatch2@0.3.0
	dispatch@0.2.0
	displaydoc@0.2.5
	dlib@0.5.2
	document-features@0.2.12
	downcast-rs@1.2.1
	dpi@0.1.2
	ecolor@0.33.3
	eframe@0.33.3
	egui-wgpu@0.33.3
	egui-winit@0.33.3
	egui@0.33.3
	egui_glow@0.33.3
	either@1.15.0
	emath@0.33.3
	encoding_rs@0.8.35
	endi@1.1.1
	enum-map-derive@0.17.0
	enum-map@2.7.3
	enumflags2@0.7.12
	enumflags2_derive@0.7.12
	enumset@1.1.10
	enumset_derive@0.14.0
	epaint@0.33.3
	epaint_default_fonts@0.33.3
	equivalent@1.0.2
	errno@0.3.14
	error-code@3.3.2
	event-listener-strategy@0.5.4
	event-listener@5.4.1
	fastrand@2.3.0
	fax@0.2.6
	fax_derive@0.2.0
	fdeflate@0.3.7
	find-msvc-tools@0.1.7
	flate2@1.1.8
	fnv@1.0.7
	foldhash@0.2.0
	fontconfig-parser@0.5.8
	fontdb@0.23.0
	foreign-types-macros@0.2.3
	foreign-types-shared@0.3.1
	foreign-types@0.5.0
	form_urlencoded@1.2.2
	futures-core@0.3.31
	futures-io@0.3.31
	futures-lite@2.6.1
	futures-macro@0.3.31
	futures-task@0.3.31
	futures-util@0.3.31
	gethostname@1.1.0
	getrandom@0.2.17
	getrandom@0.3.4
	gl_generator@0.14.0
	glam@0.14.0
	glam@0.15.2
	glam@0.16.0
	glam@0.17.3
	glam@0.18.0
	glam@0.19.0
	glam@0.20.5
	glam@0.21.3
	glam@0.22.0
	glam@0.23.0
	glam@0.24.2
	glam@0.25.0
	glam@0.27.0
	glam@0.28.0
	glam@0.29.3
	glam@0.30.10
	glob@0.3.3
	glow@0.16.0
	glutin-winit@0.5.0
	glutin@0.32.3
	glutin_egl_sys@0.7.1
	glutin_glx_sys@0.6.1
	glutin_wgl_sys@0.6.1
	half@2.7.1
	hashbrown@0.16.1
	heck@0.5.0
	hermit-abi@0.5.2
	hex@0.4.3
	hexf-parse@0.2.1
	icu_collections@2.1.1
	icu_locale_core@2.1.1
	icu_normalizer@2.1.1
	icu_normalizer_data@2.1.1
	icu_properties@2.1.2
	icu_properties_data@2.1.2
	icu_provider@2.1.1
	ident_case@1.0.1
	idna@1.1.0
	idna_adapter@1.2.1
	image@0.25.9
	imageproc@0.26.2
	indexmap@2.13.0
	itertools@0.13.0
	itertools@0.14.0
	itoa@1.0.17
	jni-sys@0.3.0
	jni@0.21.1
	jobserver@0.1.34
	js-sys@0.3.85
	khronos_api@3.1.0
	ksni@0.3.3
	libc@0.2.180
	libloading@0.8.9
	libm@0.2.15
	libredox@0.1.12
	linux-raw-sys@0.11.0
	linux-raw-sys@0.4.15
	litemap@0.8.1
	litrs@1.0.0
	lock_api@0.4.14
	log@0.4.29
	maplit@1.0.2
	matrixmultiply@0.3.10
	memchr@2.7.6
	memmap2@0.9.9
	memoffset@0.9.1
	minimal-lexical@0.2.1
	miniz_oxide@0.8.9
	mio@1.1.1
	moxcms@0.7.11
	naga@27.0.3
	nalgebra@0.34.1
	ndk-context@0.1.1
	ndk-sys@0.6.0+11769913
	ndk@0.9.0
	nix@0.30.1
	nohash-hasher@0.2.0
	nom@7.1.3
	num-bigint@0.4.6
	num-complex@0.4.6
	num-conv@0.2.2
	num-derive@0.4.2
	num-integer@0.1.46
	num-iter@0.1.45
	num-rational@0.4.2
	num-traits@0.2.19
	num@0.4.3
	num_enum@0.7.5
	num_enum_derive@0.7.5
	num_threads@0.1.7
	objc-sys@0.3.5
	objc2-app-kit@0.2.2
	objc2-app-kit@0.3.2
	objc2-cloud-kit@0.2.2
	objc2-contacts@0.2.2
	objc2-core-data@0.2.2
	objc2-core-foundation@0.3.2
	objc2-core-graphics@0.3.2
	objc2-core-image@0.2.2
	objc2-core-location@0.2.2
	objc2-encode@4.1.0
	objc2-foundation@0.2.2
	objc2-foundation@0.3.2
	objc2-io-surface@0.3.2
	objc2-link-presentation@0.2.2
	objc2-metal@0.2.2
	objc2-quartz-core@0.2.2
	objc2-symbols@0.2.2
	objc2-ui-kit@0.2.2
	objc2-uniform-type-identifiers@0.2.2
	objc2-user-notifications@0.2.2
	objc2@0.5.2
	objc2@0.6.3
	once_cell@1.21.3
	oorandom@11.1.5
	orbclient@0.3.50
	ordered-stream@0.2.0
	owned_ttf_parser@0.25.1
	owo-colors@4.2.3
	pad@0.1.6
	page_size@0.6.0
	parking@2.2.1
	parking_lot@0.12.5
	parking_lot_core@0.9.12
	paste@1.0.15
	pastey@0.2.1
	percent-encoding@2.3.2
	pico-args@0.5.0
	pin-project-internal@1.1.10
	pin-project-lite@0.2.16
	pin-project@1.1.10
	pin-utils@0.1.0
	pkg-config@0.3.32
	plotters-backend@0.3.7
	plotters-svg@0.3.7
	plotters@0.3.7
	png@0.18.0
	polling@3.11.0
	portable-atomic-util@0.2.4
	portable-atomic@1.13.0
	potential_utf@0.1.4
	powerfmt@0.2.0
	ppv-lite86@0.2.21
	pretty_assertions@1.4.1
	proc-macro-crate@3.4.0
	proc-macro2@1.0.105
	profiling@1.0.17
	pxfm@0.1.27
	quick-error@2.0.1
	quick-xml@0.38.4
	quick-xml@0.39.0
	quote@1.0.43
	r-efi@5.3.0
	rand@0.9.2
	rand_chacha@0.9.0
	rand_core@0.9.5
	rand_distr@0.5.1
	raw-window-handle@0.6.2
	rawpointer@0.2.1
	rayon-core@1.13.0
	rayon@1.11.0
	redox_syscall@0.4.1
	redox_syscall@0.5.18
	redox_syscall@0.7.0
	regex-automata@0.4.13
	regex-syntax@0.8.8
	regex@1.12.2
	renderdoc-sys@1.1.0
	roxmltree@0.20.0
	rustc-hash@1.1.0
	rustc-hash@2.1.1
	rustix@0.38.44
	rustix@1.1.3
	rustversion@1.0.22
	ryu@1.0.22
	safe_arch@0.7.4
	same-file@1.0.6
	scoped-tls@1.0.1
	scopeguard@1.2.0
	serde@1.0.228
	serde_core@1.0.228
	serde_derive@1.0.228
	serde_json@1.0.149
	serde_repr@0.1.20
	serde_spanned@1.0.4
	serde_yaml@0.9.34+deprecated
	shlex@1.3.0
	signal-hook-registry@1.4.8
	simba@0.9.1
	simd-adler32@0.3.8
	simplelog@0.12.2
	slab@0.4.11
	slotmap@1.1.1
	smallvec@1.15.1
	smithay-client-toolkit@0.19.2
	smithay-client-toolkit@0.20.0
	smithay-clipboard@0.7.3
	smol_str@0.2.2
	socket2@0.6.1
	stable_deref_trait@1.2.1
	static_assertions@1.1.0
	strum@0.27.2
	strum_macros@0.27.2
	syn@2.0.114
	synstructure@0.13.2
	tempfile@3.24.0
	termcolor@1.4.1
	thiserror-impl@1.0.69
	thiserror-impl@2.0.17
	thiserror@1.0.69
	thiserror@2.0.17
	tiff@0.10.3
	time-core@0.1.9
	time-macros@0.2.30
	time@0.3.51
	timerfd-mio@0.1.0
	tiny-keccak@2.0.2
	tinystr@0.8.2
	tinytemplate@1.2.1
	tinyvec@1.10.0
	tinyvec_macros@0.1.1
	tokio-macros@2.6.0
	tokio@1.49.0
	toml@0.9.11+spec-1.1.0
	toml_datetime@0.7.5+spec-1.1.0
	toml_edit@0.23.10+spec-1.0.0
	toml_parser@1.0.6+spec-1.1.0
	toml_writer@1.0.6+spec-1.1.0
	tracing-attributes@0.1.31
	tracing-core@0.1.36
	tracing@0.1.44
	ttf-parser@0.25.1
	type-map@0.5.1
	typenum@1.19.0
	uds_windows@1.1.0
	unicode-ident@1.0.22
	unicode-properties@0.1.4
	unicode-segmentation@1.12.0
	unicode-width@0.1.14
	unsafe-libyaml@0.2.11
	url@2.5.8
	utf8_iter@1.0.4
	uuid@1.19.0
	version_check@0.9.5
	walkdir@2.5.0
	wasi@0.11.1+wasi-snapshot-preview1
	wasip2@1.0.1+wasi-0.2.4
	wasm-bindgen-futures@0.4.58
	wasm-bindgen-macro-support@0.2.108
	wasm-bindgen-macro@0.2.108
	wasm-bindgen-shared@0.2.108
	wasm-bindgen@0.2.108
	wayland-backend@0.3.12
	wayland-client@0.31.12
	wayland-csd-frame@0.3.0
	wayland-cursor@0.31.12
	wayland-protocols-experimental@20250721.0.1
	wayland-protocols-misc@0.3.10
	wayland-protocols-plasma@0.3.10
	wayland-protocols-wlr@0.3.10
	wayland-protocols@0.32.10
	wayland-scanner@0.31.8
	wayland-sys@0.31.8
	web-sys@0.3.85
	web-time@1.1.0
	webbrowser@1.0.6
	weezl@0.1.12
	wgpu-core-deps-windows-linux-android@27.0.0
	wgpu-core@27.0.3
	wgpu-hal@27.0.4
	wgpu-types@27.0.1
	wgpu@27.0.1
	wide@0.7.33
	winapi-i686-pc-windows-gnu@0.4.0
	winapi-util@0.1.11
	winapi-x86_64-pc-windows-gnu@0.4.0
	winapi@0.3.9
	windows-link@0.2.1
	windows-sys@0.45.0
	windows-sys@0.52.0
	windows-sys@0.59.0
	windows-sys@0.60.2
	windows-sys@0.61.2
	windows-targets@0.42.2
	windows-targets@0.52.6
	windows-targets@0.53.5
	windows_aarch64_gnullvm@0.42.2
	windows_aarch64_gnullvm@0.52.6
	windows_aarch64_gnullvm@0.53.1
	windows_aarch64_msvc@0.42.2
	windows_aarch64_msvc@0.52.6
	windows_aarch64_msvc@0.53.1
	windows_i686_gnu@0.42.2
	windows_i686_gnu@0.52.6
	windows_i686_gnu@0.53.1
	windows_i686_gnullvm@0.52.6
	windows_i686_gnullvm@0.53.1
	windows_i686_msvc@0.42.2
	windows_i686_msvc@0.52.6
	windows_i686_msvc@0.53.1
	windows_x86_64_gnu@0.42.2
	windows_x86_64_gnu@0.52.6
	windows_x86_64_gnu@0.53.1
	windows_x86_64_gnullvm@0.42.2
	windows_x86_64_gnullvm@0.52.6
	windows_x86_64_gnullvm@0.53.1
	windows_x86_64_msvc@0.42.2
	windows_x86_64_msvc@0.52.6
	windows_x86_64_msvc@0.53.1
	winit@0.30.12
	winnow@0.7.14
	wit-bindgen@0.46.0
	writeable@0.6.2
	x11-dl@2.21.0
	x11rb-protocol@0.13.2
	x11rb@0.13.2
	xcursor@0.3.10
	xdg@3.0.0
	xim-ctext@0.4.0
	xim-parser@0.2.2
	xim@0.5.0
	xkbcommon-dl@0.4.2
	xkbcommon@0.9.0
	xkeysym@0.2.1
	xml-rs@0.8.28
	yansi@1.0.1
	yoke-derive@0.8.1
	yoke@0.8.1
	zbus@5.13.2
	zbus_macros@5.13.2
	zbus_names@4.3.1
	zerocopy-derive@0.8.33
	zerocopy@0.8.33
	zerofrom-derive@0.1.6
	zerofrom@0.1.6
	zerotrie@0.2.3
	zerovec-derive@0.11.2
	zerovec@0.11.5
	zmij@1.0.14
	zune-core@0.4.12
	zune-jpeg@0.4.21
	zvariant@5.9.2
	zvariant_derive@5.9.2
	zvariant_utils@3.3.0
"

RUST_MIN_VER="1.88.0"

inherit cargo gnome2-utils meson xdg

DESCRIPTION="Korean IME (Rust engine with GTK/Qt/XIM/Wayland frontends)"
HOMEPAGE="https://github.com/Riey/kime"
SRC_URI="
	https://github.com/Riey/kime/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	${CARGO_CRATE_URIS}
"

LICENSE="GPL-3+"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 BSD Boost-1.0 CC0-1.0 ISC MIT MPL-2.0 OFL-1.1
	UbuntuFontLicense-1.0 Unicode-3.0 Unlicense ZLIB
"
SLOT="0"
KEYWORDS="~amd64"
IUSE="X +candidate-window debug +gtk3 +gtk4 qt6 wayland"
REQUIRED_USE="|| ( X wayland )"

DEPEND="
	gtk3? ( x11-libs/gtk+:3 )
	gtk4? ( gui-libs/gtk:4 )
	qt6? ( dev-qt/qtbase:6=[gui] )
	wayland? ( x11-libs/libxkbcommon )
"
RDEPEND="
	${DEPEND}
	sys-apps/dbus
	candidate-window? (
		media-libs/libglvnd
		x11-libs/libxkbcommon
		wayland? ( dev-libs/wayland )
		X? (
			x11-libs/libxkbcommon[X]
			x11-libs/libX11
			x11-libs/libXcursor
			x11-libs/libXi
			x11-libs/libXrandr
		)
	)
"
BDEPEND="
	virtual/pkgconfig
"

# v3.2.0's meson.build runs cargo from the build dir without --manifest-path
# and expects artifacts in ${S}/target, so build inside the source tree.
BUILD_DIR="${S}/build"

# Built by cargo as a cdylib, upstream does not set a SONAME
QA_SONAME="usr/lib.*/libkime_engine.so"

src_configure() {
	local emesonargs=(
		-Dcargo_profile=$(usex debug debug release)
		-Dsystem_engine=false
		-Dinstall_headers=true
		-Dinstall_docs=false
		-Dcheck=enabled
		$(meson_feature gtk3)
		$(meson_feature gtk4)
		-Dqt5=disabled
		$(meson_feature qt6)
		$(meson_feature X xim)
		$(meson_feature wayland)
		-Dindicator=enabled
		$(meson_feature candidate-window candidate_window)
		-Dqt6_plugindir="${EPREFIX}/usr/$(get_libdir)/qt6/plugins"
	)
	meson_src_configure
}

src_compile() {
	cargo_env meson_src_compile
}

src_test() {
	cargo_src_test --workspace
}

src_install() {
	meson_src_install
	dodoc README.md README.ko.md NOTICE.md docs/CHANGELOG.md res/default_config.yaml
	docompress -x /usr/share/doc/${PF}/default_config.yaml
}

pkg_postinst() {
	xdg_pkg_postinst
	use gtk3 && gnome2_query_immodules_gtk3

	elog "To use kime, set the following environment variables"
	elog "(e.g. in ~/.xprofile or /etc/environment):"
	elog "  GTK_IM_MODULE=kime"
	elog "  QT_IM_MODULE=kime"
	elog "  XMODIFIERS=@im=kime"
	elog
	elog "The default configuration is installed at"
	elog "  ${EPREFIX}/usr/share/doc/${PF}/default_config.yaml"
	elog "Copy it to ~/.config/kime/config.yaml to customize."
}

pkg_postrm() {
	xdg_pkg_postrm
	use gtk3 && gnome2_query_immodules_gtk3
}
