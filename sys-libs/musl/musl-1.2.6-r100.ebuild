# Copyright 2026 Emily <info@emy.sh>
# SPDX-License-Identifier: GPL-2.0-only

EAPI=8

DESCRIPTION="Meta-package redirecting sys-libs/musl to sys-libs/dmusl"
HOMEPAGE="https://github.com/EmilyCSh/dmusl"

LICENSE="metapackage"
SLOT="0"
KEYWORDS="-* ~amd64"
IUSE="crypt headers-only split-usr"

RDEPEND="sys-libs/dmusl[crypt?,headers-only?,split-usr?]"
