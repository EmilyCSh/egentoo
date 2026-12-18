# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# https://gitlab.freedesktop.org/mesa/mesa/-/merge_requests/40601#note_3639099
LLVM_COMPAT=( 22 23 )
inherit cmake llvm-r2

DESCRIPTION="OpenCL C library (mesa fork)"
HOMEPAGE="https://gitlab.freedesktop.org/karolherbst/mesa-libclc"

if [[ ${PV} =~ .9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://gitlab.freedesktop.org/karolherbst/mesa-libclc"
	EGIT_BRANCH="llvm_$(ver_cut 1)"
else
	SRC_URI="https://gitlab.freedesktop.org/karolherbst/mesa-libclc/-/archive/${PV}/mesa-libclc-${PV}.tar.bz2"
	KEYWORDS="~amd64"
fi

LICENSE="Apache-2.0-with-LLVM-exceptions || ( MIT BSD )"
SLOT="0"

BDEPEND="
	$(llvm_gen_dep '
		>=dev-util/spirv-llvm-translator-${LLVM_SLOT}:*
		llvm-core/clang:${LLVM_SLOT}
	')
"

src_configure() {
	local mycmakeargs=(
		-DLLVM_ROOT="$(get_llvm_prefix -d)"
	)
	cmake_src_configure
}
