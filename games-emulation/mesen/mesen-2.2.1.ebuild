# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DOTNET_PKG_COMPAT="8.0"
NUGETS="
avalonia.angle.windows.natives@2.1.25547.20250602
avalonia.avaloniaedit@11.4.1
avalonia.buildservices@11.3.2
avalonia.controls.colorpicker@11.3.14
avalonia.desktop@11.3.14
avalonia.freedesktop@11.3.14
avalonia.native@11.3.14
avalonia.reactiveui@11.3.8
avalonia.remote.protocol@11.3.14
avalonia.skia@11.3.14
avalonia.themes.fluent@11.3.14
avalonia.win32@11.3.14
avalonia.x11@11.3.14
avalonia@11.3.14
communitytoolkit.mvvm@8.4.0
dock.avalonia@11.3.0.2
dock.controls.proportionalstackpanel@11.3.0.2
dock.controls.recycling.model@11.3.0.2
dock.controls.recycling@11.3.0.2
dock.markupextension@11.3.0.2
dock.model.mvvm@11.3.0.2
dock.model@11.3.0.2
dock.settings@11.3.0.2
dotnet.bundle@0.9.13
dynamicdata@8.3.27
dynamicdata@8.4.1
elfsharp@2.17.3
fody@6.8.0
harfbuzzsharp.nativeassets.linux@8.3.1.1
harfbuzzsharp.nativeassets.macos@8.3.1.1
harfbuzzsharp.nativeassets.webassembly@8.3.1.1
harfbuzzsharp.nativeassets.win32@8.3.1.1
harfbuzzsharp@8.3.1.1
microcom.runtime@0.11.0
reactiveui.fody@19.5.41
reactiveui@19.5.41
reactiveui@20.1.1
skiasharp.nativeassets.linux@2.88.9
skiasharp.nativeassets.macos@2.88.9
skiasharp.nativeassets.webassembly@2.88.9
skiasharp.nativeassets.win32@2.88.9
skiasharp@2.88.9
splat@14.8.12
splat@15.1.1
system.componentmodel.annotations@5.0.0
system.io.pipelines@8.0.0
system.reactive@6.0.0
system.reactive@6.0.1
system.text.encodings.web@8.0.0
system.text.json@8.0.0
tmds.dbus.protocol@0.21.3
"

inherit desktop dotnet-pkg toolchain-funcs xdg

DESCRIPTION="Multi-system emulator (NES, SNES, GB, GBA, PCE, SMS, WS)"
HOMEPAGE="https://github.com/nesdev-org/MesenCE"
SRC_URI="https://github.com/nesdev-org/MesenCE/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"
SRC_URI+=" ${NUGET_URIS} "
S="${WORKDIR}/MesenCE-${PV}"

LICENSE="GPL-3+ MIT public-domain"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

RDEPEND="
	dev-libs/libevdev
	media-libs/fontconfig
	media-libs/libglvnd[X]
	media-libs/libsdl2
	x11-libs/gtk+:3[X]
	x11-libs/libICE
	x11-libs/libSM
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXext
	x11-libs/libXi
	x11-libs/libXrandr
"

DEPEND="${RDEPEND}"

BDEPEND="
	app-arch/zip
	virtual/pkgconfig
"

PATCHES=(
	"${FILESDIR}"/${P}-local-restore.patch
	"${FILESDIR}"/${P}-native-libs.patch
	"${FILESDIR}"/${P}-no-self-update.patch
	"${FILESDIR}"/${P}-no-portable.patch
	"${FILESDIR}"/${P}-mime.patch
)

DOTNET_PKG_PROJECTS=( UI/UI.csproj )
# Release build, also drops Avalonia.Diagnostics
DOTNET_PKG_RESTORE_EXTRA_ARGS=( -p:OptimizeUi=true )
DOTNET_PKG_BUILD_EXTRA_ARGS=( -p:OptimizeUi=true )

src_prepare() {
	sed -i Linux/appimage/Mesen.desktop \
		-e "s|^Exec=Mesen|Exec=${PN}|" \
		-e "s|^Icon=Mesen|Icon=${PN}|" \
		|| die
	dotnet-pkg_src_prepare
}

src_compile() {
	# Needed for force-inlining, breaks the build without LTO
	local mesenflags="${CXXFLAGS}"
	tc-is-lto && mesenflags+=" -DHAVE_LTO"
	local mymakeargs=(
		# Avoid forcing clang and -Werror
		USE_GCC=true # Misleading
		CC="$(tc-getCC)"
		CXX="$(tc-getCXX)"
		# Makefile normally ignores user flags and forces -O3
		CFLAGS="-fPIC -Wall ${CFLAGS}"
		MESENFLAGS="${mesenflags}"
		LINKOPTIONS="${LDFLAGS}"
		# Don't bundle libraries
		STATICLINK=false
		SYSTEM_LIBEVDEV=true
	)
	emake "${mymakeargs[@]}" core
	# Install the core alongside the UI
	mkdir -p "${DOTNET_PKG_OUTPUT}" || die
	cp "InteropDLL/obj.${DOTNET_PKG_RUNTIME}/MesenCore.so" "${DOTNET_PKG_OUTPUT}" || die
	dotnet-pkg_src_compile
}

src_install() {
	# Clean up build leftovers
	rm -r "${DOTNET_PKG_OUTPUT}"/{Dependencies,Dependencies.zip,Mesen.pdb} || die
	dotnet-pkg-base_install
	dotnet-pkg-base_dolauncher "/usr/share/${P}/Mesen" "${PN}"
	newicon -s 48 Linux/appimage/Mesen.48x48.png "${PN}.png"
	newmenu Linux/appimage/Mesen.desktop "${PN}.desktop"
	einstalldocs
}
