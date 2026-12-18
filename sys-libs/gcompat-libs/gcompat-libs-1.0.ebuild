# Copyright 2026 Emily <info@emy.sh>
# SPDX-License-Identifier: GPL-2.0-only

EAPI=8

inherit toolchain-funcs

DESCRIPTION="Compatibility runtime libraries for gcompat (/usr/lib/gcompat)"
HOMEPAGE="https://github.com/EmilyCSh/dmusl"
SRC_URI="amd64? ( https://deb.debian.org/debian/pool/main/g/gcc-14/libstdc++6_14.2.0-19_amd64.deb )"
S="${WORKDIR}"

LICENSE="MIT Apache-2.0-with-LLVM-exceptions GPL-3-with-GCC-exception"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="mirror"

RDEPEND="
	llvm-runtimes/libunwind
	sys-libs/dmusl[gcompat]
"
BDEPEND="llvm-runtimes/compiler-rt"

QA_PREBUILT="usr/lib/gcompat/libstdc++.so.6*"

pkg_pretend() {
	if ! tc-is-clang; then
		die "${PN} requires Clang with compiler-rt builtins"
	fi
}

src_unpack() {
	mkdir -p "${S}" "${WORKDIR}/deb" || die
	cp "${FILESDIR}/Makefile" "${S}/" || die

	pushd "${WORKDIR}/deb" >/dev/null || die
	$(tc-getAR) x "${DISTDIR}/${A}" || die
	tar --wildcards -xf data.tar.* './usr/lib/x86_64-linux-gnu/libstdc++.so.6*' || die
	popd >/dev/null || die
}

src_compile() {
	emake \
		CC="$(tc-getCC)" \
		AR="$(tc-getAR)" \
		CFLAGS="${CFLAGS}" \
		LDFLAGS="${LDFLAGS}"
}

src_install() {
	emake \
		DESTDIR="${D}" \
		LIBDIR="${EPREFIX}/usr/lib/gcompat" \
		install

	local stdcxx
	stdcxx=$(realpath "${WORKDIR}/deb/usr/lib/x86_64-linux-gnu/libstdc++.so.6") || die
	exeinto /usr/lib/gcompat
	newexe "${stdcxx}" libstdc++.so.6
}
