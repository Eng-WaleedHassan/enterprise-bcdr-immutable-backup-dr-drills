#!/usr/bin/env python3
"""Verifies backup repository freshness (RPO) and SHA256SUMS integrity manifests.

Author: Waleed Abdel Wanis Hassan (Eng-WaleedHassan)
"""
import argparse
import hashlib
import time
from pathlib import Path


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify backup freshness and SHA256SUMS.")
    parser.add_argument("--repo-dir", required=True, help="Backup root directory")
    parser.add_argument("--max-age-hours", type=float, default=26.0, help="Maximum allowed age of newest backup")
    args = parser.parse_args()

    root = Path(args.repo_dir)
    if not root.is_dir():
        raise SystemExit(f"Backup directory does not exist: {root}")

    manifests = sorted(root.rglob("SHA256SUMS"), key=lambda p: p.stat().st_mtime, reverse=True)
    if not manifests:
        raise SystemExit("CRITICAL: No SHA256SUMS manifest found in backup repository.")

    latest = manifests[0]
    age_hours = (time.time() - latest.stat().st_mtime) / 3600.0
    if age_hours > args.max_age_hours:
        raise SystemExit(f"CRITICAL: Latest backup manifest is {age_hours:.1f}h old (SLA: {args.max_age_hours}h).")

    errors = 0
    for line in latest.read_text(encoding="utf-8").splitlines():
        if not line.strip():
            continue
        expected, rel_file = line.split(None, 1)
        target = latest.parent / rel_file.strip().lstrip("./")
        if not target.is_file() or sha256_file(target) != expected:
            print(f"[CORRUPT/MISSING] {target}")
            errors += 1
        else:
            print(f"[VERIFIED] {target.name}")

    if errors:
        raise SystemExit(f"CRITICAL: {errors} backup archive(s) failed SHA256 verification.")
    print(f"PASS: Latest backup verified ({age_hours:.1f}h old).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
