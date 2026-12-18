#!/bin/sh
# Copyright 2026 Emily <info@emy.sh>
# SPDX-License-Identifier: GPL-2.0-only

set -eu
cd "$(dirname "$0")/.."

for pkg in */*; do
	for eb in "$pkg"/*.ebuild; do
		[ -f "$eb" ] || continue
		ebuild "$eb" manifest
		break
	done
done
