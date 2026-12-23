# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit go-module

DESCRIPTION="Target File Size Video Compression for Discord with FFmpeg"
HOMEPAGE="https://github.com/zfleeman/ffmpeg4discord"

if [[ ${PV} == *9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/zfleeman/ffmpeg4discord.git"
else
	SRC_URI="https://github.com/zfleeman/ffmpeg4discord/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
	KEYWORDS="~amd64"
fi

LICENSE="GPL-3"
SLOT="0"

RDEPEND="media-video/ffmpeg[x264,gpl]"
BDEPEND=">=dev-lang/go-1.27.1"

src_compile() {
	ego build -trimpath \
		-ldflags "-X main.version=v${PV}" \
		-o ff4d ./cmd/ff4d
}

src_install() {
	dobin ff4d
	einstalldocs
}
