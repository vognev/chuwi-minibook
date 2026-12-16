# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# DKMS module for the Chuwi MiniBook X ITE IT5570E EC: thermal sensors,
# fan, keyboard backlight, keyboard/touchpad toggle (LTSM), sensor
# calibration data (GMTR), BIOS unlock.
MY_PN="minibook_ec"
MY_COMMIT="f5c629c69d3640e548b03367fd020a6920c02416"

DESCRIPTION="Chuwi MiniBook X EC platform driver (DKMS)"
HOMEPAGE="https://github.com/fstanis/chuwi-minibook"
SRC_URI="https://github.com/fstanis/chuwi-minibook/archive/${MY_COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/chuwi-minibook-${MY_COMMIT}/modules/${MY_PN}"

LICENSE="0BSD"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="sys-kernel/dkms"

src_install() {
	insinto "/usr/src/${MY_PN}-${PV}"
	doins Kbuild dkms.conf \
		minibook_ec.h \
		minibook_ec_acpi.c \
		minibook_ec_core.c \
		minibook_ec_fan.c \
		minibook_ec_i2ec.c \
		minibook_ec_kbd_backlight.c \
		minibook_ec_sysfs.c \
		minibook_ec_thermal.c

	insinto /usr/lib/modules-load.d
	doins minibook_ec.conf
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
