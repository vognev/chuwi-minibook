# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson

MY_COMMIT="ccaa3e9b6c638d29739a2f7650862835252340fc"

DESCRIPTION="Listen to iio-sensor-proxy and rotate a sway output automatically"
HOMEPAGE="https://github.com/okeri/iio-sway"
SRC_URI="https://github.com/okeri/iio-sway/archive/${MY_COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/iio-sway-${MY_COMMIT}"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="sys-apps/dbus"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/meson
	dev-build/ninja
	virtual/pkgconfig
"

pkg_postinst() {
	elog "Add 'exec iio-sway [output]' to your sway config."
	elog "Rotates eDP-1 by default; list outputs with: swaymsg -t get_outputs"
}
