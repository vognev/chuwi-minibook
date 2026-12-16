# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit linux-info

# DKMS module: resume fix for the Goodix 9110 touchscreen + OEM config
# loading. Quirk: goodix.c/goodix.h/goodix_fwupload.c are taken from the
# running kernel tree (like upstream prepare_sources.sh, but from the local
# /usr/src/linux) and goodix_resume.patch is applied on top.
MY_PN="goodix_ts"
MV="minibook1"
MY_COMMIT="f5c629c69d3640e548b03367fd020a6920c02416"

DESCRIPTION="Chuwi MiniBook X Goodix touchscreen driver with resume fix and OEM config (DKMS)"
HOMEPAGE="https://github.com/fstanis/chuwi-minibook"
SRC_URI="https://github.com/fstanis/chuwi-minibook/archive/${MY_COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/chuwi-minibook-${MY_COMMIT}/modules/${MY_PN}"

LICENSE="0BSD"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="sys-kernel/dkms"

pkg_setup() {
	linux-info_pkg_setup
	if [[ ! -f "${KV_DIR}/drivers/input/touchscreen/goodix.c" ]]; then
		eerror "goodix sources not found in ${KV_DIR}"
		eerror "Install matching gentoo-sources and retry."
		die "No goodix sources for kernel ${KV}"
	fi
}

src_prepare() {
	default

	local ts="${KV_DIR}/drivers/input/touchscreen"
	cp "${ts}"/goodix.c "${ts}"/goodix.h "${ts}"/goodix_fwupload.c "${S}/" \
		|| die "Failed to copy goodix sources from ${ts}"

	pushd "${S}" >/dev/null || die
	patch --batch --forward -p1 < goodix_resume.patch \
		|| die "goodix_resume.patch does not apply to kernel ${KV}"
	popd >/dev/null
}

src_compile() {
	# Nothing to compile: the upstream Makefile fetches goodix sources from
	# kernel.org via prepare_sources.sh; we already prepared them from the
	# local kernel tree in src_prepare. The module is built by DKMS.
	:
}

src_install() {
	insinto "/usr/src/${MY_PN}-${MV}"
	doins Kbuild dkms.conf goodix.c goodix.h goodix_fwupload.c

	insinto /lib/firmware
	# The driver requests goodix_<chip-id>_cfg.bin (9110 -> goodix_9110_cfg.bin)
	newins goodix_cfg.bin goodix_9110_cfg.bin

	insinto /etc/dracut.conf.d
	doins "${FILESDIR}"/91-goodix-fw.conf

	echo "${MY_PN}" > "${T}"/modules-load.conf
	insinto /usr/lib/modules-load.d
	newins "${T}"/modules-load.conf "${MY_PN}".conf
}

pkg_postinst() {
	# The Gentoo profile exports ARCH=amd64; kernel builds need x86_64.
	unset ARCH
	dkms add -m "${MY_PN}" -v "${MV}" \
		|| ewarn "dkms add ${MY_PN}/${MV} failed (maybe already added)"
	dkms build -m "${MY_PN}" -v "${MV}" \
		|| die "DKMS build of ${MY_PN} failed"
	dkms install -m "${MY_PN}" -v "${MV}" \
		|| die "DKMS install of ${MY_PN} failed"

	elog "The touchscreen OEM config (goodix_9110_cfg.bin) is bundled into"
	elog "the initramfs via /etc/dracut.conf.d/91-goodix-fw.conf — regenerate"
	elog "the initramfs to pick it up (dracut --force ...)."
	elog "Note: the kernel has an in-tree goodix_ts (CONFIG_TOUCHSCREEN_GOODIX=m);"
	elog "verify the DKMS variant is the one actually loaded: modinfo goodix_ts."
}

pkg_postrm() {
	unset ARCH
	dkms remove -m "${MY_PN}" -v "${MV}" --all || true
}
