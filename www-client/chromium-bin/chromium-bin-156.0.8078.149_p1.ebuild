# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CHROMIUM_LANGS="af am ar as az be bg bn bs ca cs cy da de el en-GB en-US es es-419 et eu fa
	fi fil fr fr-CA gl gu he hi hr hu hy id is it ja ka kk km kn ko ky lo lt lv mk ml mn mr
	ms my nb ne nl or pa pl pt-BR pt-PT ro ru si sk sl sq sr sr-Latn sv sw ta te th tr uk ur
	uz vi zh-CN zh-HK zh-TW zu"

inherit chromium-2 desktop pax-utils unpacker xdg

# Adatta il suffisso Debian (es. -1~deb13u1 o -1) al nome esatto presente in pool/main/c/chromium/
MY_PV="${PV/_p/-}"
SRC_URI_PREFIX="https://deb.debian.org/debian/pool/main/c/chromium"

DESCRIPTION="Open-source web browser from Google (Debian prebuilt binary)"
HOMEPAGE="https://www.chromium.org/ https://packages.debian.org/chromium"
SRC_URI="
	amd64? (
		${SRC_URI_PREFIX}/chromium_${MY_PV}_amd64.deb
		${SRC_URI_PREFIX}/chromium-common_${MY_PV}_amd64.deb
		https://deb.debian.org/debian/pool/main/n/nvidia-settings/libxnvctrl0_470.239.06-1_amd64.deb
	)
	arm64? (
		${SRC_URI_PREFIX}/chromium_${MY_PV}_arm64.deb
		${SRC_URI_PREFIX}/chromium-common_${MY_PV}_arm64.deb
	)
"

S="${WORKDIR}"

LICENSE="Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD BSD-2 Base64 Boost-1.0 CC-BY-3.0
	CC-BY-4.0 Clear-BSD FFT2D FTL IJG ISC LGPL-2 LGPL-2.1 MIT MPL-1.1 MPL-2.0 Ms-PL PSF-2
	SGI-B-2.0 SSLeay SunSoft Unicode-3.0 Unicode-DFS-2015 Unlicense UoI-NCSA ZLIB libtiff
	openssl"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"
IUSE="qt6 selinux"

RESTRICT="bindist mirror"

RDEPEND="
	>=app-accessibility/at-spi2-core-2.46.0:2
	app-misc/ca-certificates
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	>=dev-libs/nss-3.26
	media-fonts/liberation-fonts
	media-libs/alsa-lib
	media-libs/mesa[gbm(+)]
	net-print/cups
	sys-apps/dbus
	sys-apps/pciutils
	elibc_glibc? ( sys-libs/glibc )
	elibc_musl? (
		sys-libs/dmusl[gcompat]
		|| ( sys-devel/gcc sys-libs/gcompat-libs )
	)
	virtual/libudev
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3[X]
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXcursor
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/pango
	x11-misc/xdg-utils
	qt6? ( dev-qt/qtbase:6[gui,widgets] )
	selinux? ( sec-policy/selinux-chromium )
"

QA_PREBUILT="opt/chromium/*"

pkg_setup() {
	chromium_suid_sandbox_check_kernel_config
}

src_unpack() {
	local f
	for f in ${A}; do
		unpack_deb "${f}"
	done
}

src_prepare() {
	default

	pushd usr/lib/chromium/locales > /dev/null || die
	chromium_remove_language_paks
	popd > /dev/null || die

	rm -f usr/lib/chromium/libqt5_shim.so || die
	if ! use qt6; then
		rm -f usr/lib/chromium/libqt6_shim.so || die
	fi

	pax-mark m usr/lib/chromium/chromium

	cat > chromium <<- EOF || die
		#!/bin/bash
		export CHROME_DESKTOP="chromium.desktop"
		export CHROME_WRAPPER="/opt/bin/chromium"
		export LD_LIBRARY_PATH="/opt/chromium\${LD_LIBRARY_PATH:+:\$LD_LIBRARY_PATH}"
		exec /opt/chromium/chromium "\$@"
	EOF
}

src_install() {
	exeinto /opt/chromium
	doexe usr/lib/chromium/chromium
	[[ -f usr/lib/chromium/chrome_crashpad_handler ]] && doexe usr/lib/chromium/chrome_crashpad_handler

	insinto /opt/chromium
	doins -r usr/lib/chromium/locales
	doins usr/lib/chromium/*.so* usr/lib/chromium/*.pak usr/lib/chromium/*.bin usr/lib/chromium/*.dat
	use amd64 && doins usr/lib/x86_64-linux-gnu/libXNVCtrl.so.0*

	exeinto /opt/bin
	doexe chromium

	make_desktop_entry --eapi9 \
		"/opt/bin/chromium" \
		--args "%U" \
		--desktopid "chromium" \
		--name "Chromium" \
		--icon "chromium" \
		--entry "MimeType=application/xhtml+xml;text/html;text/xml;x-scheme-handler/http;x-scheme-handler/https;" \
		--entry "StartupWMClass=chromium"

	if [[ -f usr/share/icons/hicolor/48x48/apps/chromium.png ]]; then
		newicon -s 48 usr/share/icons/hicolor/48x48/apps/chromium.png chromium.png
	fi
}
