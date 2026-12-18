# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit systemd toolchain-funcs

DESCRIPTION="Apple's Multicast DNS / DNS Service Discovery daemon (POSIX port, without NSS)"
HOMEPAGE="https://github.com/EmilyCSh/mDNSResponder"

if [[ ${PV} == 9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/EmilyCSh/mDNSResponder.git"
else
	MY_COMMIT="1d283b4b853241f98d7bf8747bd712516a5773ac"
	SRC_URI="https://github.com/EmilyCSh/mDNSResponder/archive/${MY_COMMIT}.tar.gz -> ${P}.tar.gz"
	S="${WORKDIR}/mDNSResponder-${MY_COMMIT}"
	KEYWORDS="~amd64 ~arm ~arm64 ~x86"
fi

LICENSE="Apache-2.0 BSD"
SLOT="0"

DEPEND="sys-kernel/linux-headers"
RDEPEND="!net-dns/avahi[mdnsresponder-compat]"

src_compile() {
	# tls=no: do not build the mbedTLS based DNS-over-TLS support
	# OPTIONALTARG=: do not build nss_mdns
	# ST=true: leave stripping to portage
	local myemakeargs=(
		os=linux
		tls=no
		CC="$(tc-getCC)"
		LD="$(tc-getCC)"
		ST=true
		OPTIONALTARG=
		CFLAGS="${CFLAGS}"
		LINKOPTS="${LDFLAGS}"
		LIBS="-L../mDNSPosix/build/prod -ldns_sd ${LDFLAGS}"
	)

	emake -C mDNSPosix "${myemakeargs[@]}" \
		setup Daemon libdns_sd Clients
}

src_install() {
	dosbin mDNSPosix/build/prod/mdnsd
	dobin Clients/build/dns-sd

	newlib.so mDNSPosix/build/prod/libdns_sd.so libdns_sd.so.1
	dosym libdns_sd.so.1 "/usr/$(get_libdir)/libdns_sd.so"
	doheader mDNSShared/dns_sd.h

	newman mDNSShared/mDNSResponder.8 mdnsd.8

	newinitd "${FILESDIR}/mdnsd.initd" mdnsd
	newconfd "${FILESDIR}/mdnsd.confd" mdnsd
	systemd_dounit "${FILESDIR}/mdnsd.service"

	dodoc README.md
}
