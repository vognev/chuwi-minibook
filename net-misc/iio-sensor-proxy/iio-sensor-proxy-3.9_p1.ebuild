# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson

# Snapshot of https://github.com/fstanis/chuwi-minibook (iio-sensor-proxy 3.9
# fork with a dual MXC6655 accelerometer driver: hinge angle, tablet mode,
# screen auto-rotation). Adds src/drv-mxc6655-accel.c, which reads both
# sensors via raw I2C (requires the i2c-dev module) and unbinds mxc4005
# itself.
MY_COMMIT="f5c629c69d3640e548b03367fd020a6920c02416"

DESCRIPTION="IIO sensor proxy — Chuwi MiniBook X fork with dual MXC6655 support"
HOMEPAGE="https://github.com/fstanis/chuwi-minibook"
SRC_URI="https://github.com/fstanis/chuwi-minibook/archive/${MY_COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/chuwi-minibook-${MY_COMMIT}/iio-sensor-proxy"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64"
IUSE=""

# meson.build version: 3.9.minibook1; glib >= 2.76, gudev >= 237, polkit >= 0.91
RDEPEND="
	>=dev-libs/glib-2.76:2=
	dev-libs/libgudev:=
	sys-auth/polkit:=
	virtual/udev
	sys-apps/dbus
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/meson
	dev-build/ninja
	virtual/pkgconfig
"

# The package installs:
#   - systemd unit iio-sensor-proxy.service (Type=dbus, D-Bus activated)
#   - dbus policy net.hadess.SensorProxy.conf + polkit policy
#   - udev rule 80-iio-sensor-proxy.rules
#   - /usr/lib/modules-load.d/iio-sensor-proxy.conf (loads i2c-dev)

src_configure() {
	local mymesonargs=(
		# ssc-support=auto: libssc is not in the tree, disable explicitly
		-Dssc-support=disabled
		-Dgtk_doc=false
		-Dtests=false
	)
	meson_src_configure
}

pkg_postinst() {
	elog "iio-sensor-proxy is D-Bus activated automatically."
	elog "Check with: monitor-sensor"
	elog "For screen rotation in sway, add 'exec iio-sway' to your sway config."
}
