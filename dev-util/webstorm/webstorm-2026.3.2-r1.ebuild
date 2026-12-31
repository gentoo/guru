# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop wrapper toolchain-funcs

DESCRIPTION="An integrated development environment for JavaScript and related technologies"
HOMEPAGE="https://www.jetbrains.com/webstorm/"
SRC_URI="
	amd64? ( https://download.jetbrains.com/${PN}/WebStorm-${PV}.tar.gz )
	arm64? ( https://download.jetbrains.com/${PN}/WebStorm-${PV}-aarch64.tar.gz )
"

LICENSE="|| ( JetBrains-business JetBrains-classroom JetBrains-educational JetBrains-individual )
		Apache-2.0
		BSD
		CC0-1.0
		CDDL
		CDDL-1.1
		EPL-1.0
		GPL-2
		GPL-2-with-classpath-exception
		ISC
		LGPL-2.1
		LGPL-3
		MIT
		MPL-1.1
		OFL-1.1
		ZLIB
"
SLOT="0/2026"
KEYWORDS="~amd64 ~arm64"
IUSE="+bundled-xvfb wayland"

RESTRICT="bindist mirror"
QA_PREBUILT="opt/${P}/*"

BDEPEND="dev-util/debugedit
	dev-util/patchelf
"
RDEPEND="
		app-accessibility/at-spi2-core:2
		dev-libs/expat
		dev-libs/glib:2
		dev-libs/nspr
		dev-libs/nss
		media-libs/alsa-lib
		media-libs/fontconfig
		media-libs/freetype:2
		media-libs/libglvnd[X]
		media-libs/mesa
		net-print/cups
		>=sys-apps/baselayout-java-0.1.0-r1
		sys-apps/dbus
		virtual/libudev:=
		virtual/zlib:=
		x11-libs/cairo
		x11-libs/libX11
		x11-libs/libXcomposite
		x11-libs/libXdamage
		x11-libs/libXext
		x11-libs/libXfixes
		x11-libs/libXi
		x11-libs/libXrandr
		x11-libs/libXrender
		x11-libs/libXtst
		x11-libs/libxcb
		x11-libs/libxkbcommon
		x11-libs/pango
		bundled-xvfb? (
			sys-libs/pam
			sys-process/audit
		)
		!bundled-xvfb? ( x11-base/xorg-server[xvfb] )
		wayland? ( dev-libs/wayland )
"

src_unpack() {
		# WebStorm unarchived directory is in format WebStorm-xxx.yyy.zzz, not ${P}
		mkdir -p "${P}" || die
		if use amd64 ; then
			tar --strip-components=1 -xzf "${DISTDIR}"/WebStorm-${PV}.tar.gz -C "${P}" || die
		elif use arm64 ; then
			tar --strip-components=1 -xzf "${DISTDIR}"/WebStorm-${PV}-aarch64.tar.gz -C "${P}" || die
		fi
}

src_prepare() {
		tc-export OBJCOPY
		default

	if ! use arm64; then
		local remove_me=(
			plugins/profiler-asyncOne-plugin/lib/async-profiler/aarch64
		)
	elif ! use amd64; then
		local remove_me=(
			plugins/profiler-asyncOne-plugin/lib/async-profiler/amd64
		)
	fi

	rm -rv "${remove_me[@]}" || die
	rm -v jbr/lib/security/cacerts || die

	# excepting files that should be kept for remote plugins
	if ! use arm64 ; then
		local skip_remote_files=(
			"lib/ijent/ijent-aarch64-unknown-linux-musl-release"
			"plugins/gateway-plugin/lib/remote-dev-workers/remote-dev-worker-linux-arm64"
		)
	elif ! use amd64; then
		local skip_remote_files=(
			"lib/ijent/ijent-x86_64-unknown-linux-musl-release"
			"plugins/gateway-plugin/lib/remote-dev-workers/remote-dev-worker-linux-amd64"
		)
	fi

	# removing debug symbols and relocating debug files as per #876295
	# we're escaping all the files that contain $() in their name
	# as they should not be executed
	find . -type f ! -name '*$(*)*' ! -path './plugins/air-plugin/air-session/*' -print0 |
		while IFS= read -r -d '' file; do
		for skip in "${skip_remote_files[@]}"; do
			[[ ${file} == ./"${skip}" ]] && continue 2
		done
		if file "${file}" | grep -qE "ELF (32|64)-bit"; then
			${OBJCOPY} --remove-section .note.gnu.build-id "${file}" || die
			debugedit -b "${EPREFIX}/opt/${PN}" -d "/usr/lib/debug" -i "${file}" || die
		fi
	done

		patchelf --set-rpath '$ORIGIN' "plugins/jcef-plugin/jcef/libjcef.so" || die
		patchelf --set-rpath '$ORIGIN' "plugins/jcef-plugin/jcef/jcef_helper" || die

		if use bundled-xvfb; then
				patchelf --set-rpath '$ORIGIN/../lib' plugins/remote-dev-server/selfcontained/bin/{Xvfb,xkbcomp} || die
				patchelf --set-rpath '$ORIGIN' plugins/remote-dev-server/selfcontained/lib/lib*.so* || die
		else
				rm -r plugins/remote-dev-server/selfcontained || die
				sed -i '\|^export REMOTE_DEV_SERVER_IS_NATIVE_LAUNCHER|a export REMOTE_DEV_SERVER_USE_SELF_CONTAINED_LIBS=0' \
					bin/remote-dev-server.sh || die
		fi

		if ! use wayland; then
				sed -i 's|^-Dawt.toolkit.name=.*|-Dawt.toolkit.name=XToolkit|' bin/webstorm64.vmoptions || die
		fi
}

src_install() {
		local dir="/opt/${P}"

		# foreign-arch binaries kept for remote plugins; the host strip
		# cannot parse them
		if ! use arm64 ; then
			dostrip -x "${dir}"/lib/ijent/ijent-aarch64-unknown-linux-musl-release
			dostrip -x "${dir}"/plugins/gateway-plugin/lib/remote-dev-workers/remote-dev-worker-linux-arm64
		elif ! use amd64 ; then
			dostrip -x "${dir}"/lib/ijent/ijent-x86_64-unknown-linux-musl-release
			dostrip -x "${dir}"/plugins/gateway-plugin/lib/remote-dev-workers/remote-dev-worker-linux-amd64
		fi

		dostrip -x "${dir}"/plugins/air-plugin/air-session

		insinto "${dir}"
		doins -r *
		fperms 755 "${dir}"/bin/{"${PN}",fsnotifier,format.sh,inspect.sh,jetbrains_client.sh,ltedit.sh,remote-dev-server,remote-dev-server.sh,restarter}
		fperms 755 "${dir}"/jbr/bin/{java,javac,javadoc,jcmd,jdb,jfr,jhsdb,jinfo,jmap,jps,jrunscript,jstack,jstat,jwebserver,keytool,rmiregistry,serialver}
		fperms 755 "${dir}"/jbr/lib/{jexec,jspawnhelper}
		fperms 755 "${dir}"/plugins/jcef-plugin/jcef/{cef_server,chrome-sandbox,jcef_helper}
		fperms 755 "${dir}"/plugins/remote-dev-server/bin/launcher.sh
		use bundled-xvfb && fperms 755 "${dir}"/plugins/remote-dev-server/selfcontained/bin/{Xvfb,xkbcomp}
		fperms 755 "${dir}"/plugins/air-plugin/air-session/linux-$(usex amd64 x86_64 aarch64)/{air-ide,air-session}

		dosym -r /etc/ssl/certs/java/cacerts "${dir}"/jbr/lib/security/cacerts

		make_wrapper "${PN}" "${dir}"/bin/"${PN}"
		newicon bin/"${PN}".svg "${PN}".svg
		make_desktop_entry "${PN}" "WebStorm ${PV}" "${PN}" "Development;IDE;"

		# recommended by: https://confluence.jetbrains.com/display/IDEADEV/Inotify+Watches+Limit
		insinto /usr/lib/sysctl.d
		newins - 30-"${PN}"-inotify-watches.conf <<<"fs.inotify.max_user_watches = 524288"
}
