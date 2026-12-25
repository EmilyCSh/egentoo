#!/usr/bin/env python3
# Copyright 2026 Emily <info@emy.sh>
# SPDX-License-Identifier: GPL-2.0-only

import sys

import portage
from portage.versions import pkgcmp, pkgsplit

OVERLAY = "egentoo"
UPSTREAM = "gentoo"

def find_outdated_packages() -> list[tuple[str, str, str, str]]:
    portagedb = portage.db[portage.root]["porttree"].dbapi

    overlay_path = portagedb.getRepositoryPath(OVERLAY)
    if not overlay_path:
        raise RuntimeError(f"Repository '{OVERLAY}' not found in Portage config")

    upstream_path = portagedb.getRepositoryPath(UPSTREAM)
    if not upstream_path:
        raise RuntimeError(f"Repository '{UPSTREAM}' not found in Portage config")

    outdated: list[tuple[str, str, str, str]] = []

    for cp in sorted(portagedb.cp_all(trees=[overlay_path])):
        ov_visible = portagedb.xmatch("match-visible", f"{cp}::{OVERLAY}")

        if not ov_visible:
            continue

        up_visible_all = portagedb.xmatch("match-visible", f"{cp}::{UPSTREAM}")
        if not up_visible_all:
            continue

        ov_by_slot: dict[str, list[str]] = {}
        for cpv in ov_visible:
            slot = portagedb.aux_get(cpv, ["SLOT"], myrepo=OVERLAY)[0].split("/", 1)[0]
            ov_by_slot.setdefault(slot, []).append(cpv)

        up_by_slot: dict[str, list[str]] = {}
        for cpv in up_visible_all:
            slot = portagedb.aux_get(cpv, ["SLOT"], myrepo=UPSTREAM)[0].split("/", 1)[0]
            up_by_slot.setdefault(slot, []).append(cpv)

        for slot, ov_cpvs in sorted(ov_by_slot.items()):
            up_cpvs = up_by_slot.get(slot)
            if not up_cpvs:
                continue

            ov_best = portage.best(ov_cpvs)
            up_best = portage.best(up_cpvs)
            ov_parts = pkgsplit(ov_best)
            up_parts = pkgsplit(up_best)

            if ov_parts is None or up_parts is None:
                continue

            if pkgcmp(ov_parts, up_parts) < 0:
                outdated.append((cp, slot, ov_best, up_best))

        ov_overall_best = portage.best(ov_visible)
        up_overall_best = portage.best(up_visible_all)
        up_overall_slot = portagedb.aux_get(
            up_overall_best, ["SLOT"], myrepo=UPSTREAM
        )[0].split("/", 1)[0]

        if up_overall_slot not in ov_by_slot:
            ov_parts = pkgsplit(ov_overall_best)
            up_parts = pkgsplit(up_overall_best)
            if (
                ov_parts is not None
                and up_parts is not None
                and pkgcmp(ov_parts, up_parts) < 0
            ):
                outdated.append((cp, up_overall_slot, ov_overall_best, up_overall_best))

    return outdated


def main() -> int:
    try:
        outdated = find_outdated_packages()
    except RuntimeError as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 2

    if not outdated:
        print(
            f"OK: All packages in ::{OVERLAY} "
            f"are up to date with ::{UPSTREAM}."
        )
        return 0

    pkg_word = "package" if len(outdated) == 1 else "packages"
    print(
        f"ERROR: ::{UPSTREAM} has {len(outdated)} newer {pkg_word} than "
        f"::{OVERLAY} (would be installed from ::{UPSTREAM}):",
        file=sys.stderr,
    )
    for cp, slot, ov_cpv, up_cpv in outdated:
        ov_ver = ov_cpv.removeprefix(f"{cp}-")
        up_ver = up_cpv.removeprefix(f"{cp}-")
        
        print(
            f"  - {cp}:{slot}: "
            f"::{OVERLAY} ({ov_ver}) < ::{UPSTREAM} ({up_ver})",
            file=sys.stderr,
        )

    return 1


if __name__ == "__main__":
    sys.exit(main())
