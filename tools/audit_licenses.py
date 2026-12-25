#!/usr/bin/env python3
"""
Spike 0 Gate G7 / Release Gate RG-02:
Audits every resolved package in pubspec.lock against ~/.pub-cache LICENSE files
and fails immediately if any copyleft license (GPL / AGPL / LGPL) is detected.
"""

from __future__ import annotations

import json
import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PKG_CONFIG = ROOT / ".dart_tool" / "package_config.json"

FORBIDDEN_HEADER_PATTERNS = [
    re.compile(r"\bGNU\s+AFFERO\s+GENERAL\s+PUBLIC\s+LICENSE\b", re.IGNORECASE),
    re.compile(r"\bGNU\s+GENERAL\s+PUBLIC\s+LICENSE\b", re.IGNORECASE),
    re.compile(r"\bGNU\s+LESSER\s+GENERAL\s+PUBLIC\s+LICENSE\b", re.IGNORECASE),
]

PERMISSIVE_SIGNATURES = [
    ("MPL-2.0 (weak file-level; Linux-only transitive)", re.compile(r"Mozilla Public License Version 2\.0", re.I)),
    ("MIT", re.compile(r"MIT License|Permission is hereby granted, free of charge", re.I)),
    ("BSD-3-Clause", re.compile(r"Redistribution and use in source and binary forms.*Neither the name", re.I | re.S)),
    ("BSD-2-Clause", re.compile(r"Redistribution and use in source and binary forms", re.I)),
    ("Apache-2.0", re.compile(r"Apache License.*Version 2\.0", re.I | re.S)),
    ("ISC", re.compile(r"ISC License", re.I)),
    ("CC0/Public-Domain", re.compile(r"CC0|Public Domain|Unlicense", re.I)),
]

FLUTTER_SDK_PACKAGES = {"flutter", "flutter_localizations", "flutter_web_plugins", "flutter_test", "sky_engine"}


def detect_license(text: str) -> str:
    header = "\n".join(text.splitlines()[:25])
    for name, pat in PERMISSIVE_SIGNATURES:
        if pat.search(header):
            return name
    for name, pat in PERMISSIVE_SIGNATURES:
        if pat.search(text):
            return name
    return "UNKNOWN"


def main() -> int:
    if not PKG_CONFIG.exists():
        print("ERROR: .dart_tool/package_config.json not found. Run `flutter pub get` first.", file=sys.stderr)
        return 1

    cfg = json.loads(PKG_CONFIG.read_text(encoding="utf-8"))
    packages = cfg.get("packages", [])

    # Read pubspec.lock to know which packages are direct/transitive runtime vs dev-only.
    lock_text = (ROOT / "pubspec.lock").read_text(encoding="utf-8")
    dep_kind: dict[str, str] = {}
    cur_pkg = None
    for line in lock_text.splitlines():
        m_pkg = re.match(r"^  ([a-zA-Z0-9_]+):\s*$", line)
        if m_pkg:
            cur_pkg = m_pkg.group(1)
        elif cur_pkg and "dependency:" in line:
            dep_kind[cur_pkg] = line.split(":", 1)[1].strip().strip('"')

    failures = []
    audited = 0
    for pkg in packages:
        name = pkg["name"]
        if name == "panchangam":
            continue
        kind = dep_kind.get(name, "unknown")
        root_uri = pkg["rootUri"]
        if root_uri.startswith("file://"):
            pkg_dir = Path(root_uri[len("file://") :])
        else:
            pkg_dir = (PKG_CONFIG.parent / root_uri).resolve()

        lic_path = None
        for cand in ("LICENSE", "LICENSE.md", "LICENSE.txt", "COPYING"):
            p = pkg_dir / cand
            if p.exists():
                lic_path = p
                break

        if name in FLUTTER_SDK_PACKAGES:
            audited += 1
            if kind == "direct main":
                print(f"  [OK] {name:24s} ({kind:12s}) -> BSD-3-Clause (Flutter SDK)")
            continue

        if lic_path is None:
            if kind in ("direct main", "transitive"):
                failures.append((name, kind, "MISSING_LICENSE_FILE"))
            continue

        text = lic_path.read_text(encoding="utf-8", errors="replace")
        header = "\n".join(text.splitlines()[:25])
        audited += 1
        for pat in FORBIDDEN_HEADER_PATTERNS:
            if pat.search(header):
                failures.append((name, kind, f"FORBIDDEN_COPYLEFT ({pat.pattern})"))
                break
        else:
            lic = detect_license(text)
            if kind == "direct main":
                print(f"  [OK] {name:24s} ({kind:12s}) -> {lic}")

    print(f"\nAudited {audited} resolved packages in package_config.json.")
    if failures:
        print("LICENSE AUDIT FAILED:")
        for item in failures:
            print(" ", item)
        return 1
    print("GATE G7 LICENSE AUDIT: PASS (0 copyleft / missing runtime licenses).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
