# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# DKMS module: unhides BIOS-gated Intel DPTF devices (sets GNVS flags)
# so that thermald/DPTF can work.
MY_PN="dptf_enabler"
MY_COMMIT="f5c629c69d3640e548b03367fd020a6920c02416"

DESCRIPTION="Unhide BIOS-gated Intel DPTF devices on Chuwi MiniBook X (DKMS)"
HOMEPAGE="https://github.com/fstanis/chuwi-minibook"
SRC_URI="https://github.com/fstanis/chuwi-minibook/archive/${MY_COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/chuwi-minibook-${MY_COMMIT}/modules/${MY_PN}"

LICENSE="0BSD"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="sys-kernel/dkms"

src_install() {
	insinto "/usr/src/${MY_PN}-${PV}"
	doins Kbuild dkms.conf dptf_enabler.c

	insinto /usr/lib/modules-load.d
	doins dptf_enabler.conf
}

pkg_postinst() {
	# The Gentoo profile exports ARCH=amd64; kernel builds need x86_64.
	unset ARCH
	dkms add -m "${MY_PN}" -v "${PV}" \
		|| ewarn "dkms add ${MY_PN}/${PV} failed (maybe already added)"
	dkms build -m "${MY_PN}" -v "${PV}" \
		|| die "DKMS build of ${MY_PN} failed"
	dkms install -m "${MY_PN}" -v "${PV}" \
		|| die "DKMS install of ${MY_PN} failed"
}

pkg_postrm() {
	unset ARCH
	dkms remove -m "${MY_PN}" -v "${PV}" --all || true
}
