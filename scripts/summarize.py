#!/usr/bin/env python3
"""Summarise Prowler results and compare BEFORE and AFTER scans.

Usage:
    scripts/summarize.py [reports_dir]

Reads the newest top-level CSV in <reports_dir>/before and <reports_dir>/after,
counts findings by status, and prints the number of failed checks fixed. Uses
only the standard library.
"""

from __future__ import annotations

import csv
import sys
from collections import Counter
from pathlib import Path

STATUS_COLUMN = "status"


def newest_csv(directory: Path) -> Path | None:
    """Return the most recently modified top-level CSV in a directory."""
    candidates = sorted(directory.glob("*.csv"), key=lambda p: p.stat().st_mtime)
    return candidates[-1] if candidates else None


def count_statuses(path: Path) -> Counter[str]:
    """Count findings per status (PASS, FAIL, MANUAL, ...) in a Prowler CSV."""
    with path.open(newline="", encoding="utf-8-sig") as handle:
        header = handle.readline()
        handle.seek(0)
        delimiter = ";" if header.count(";") >= header.count(",") else ","
        reader = csv.DictReader(handle, delimiter=delimiter)
        if reader.fieldnames is None:
            raise ValueError(f"{path} is empty")

        columns = {name.strip().lower(): name for name in reader.fieldnames}
        if STATUS_COLUMN not in columns:
            raise ValueError(f"{path} has no '{STATUS_COLUMN}' column")

        key = columns[STATUS_COLUMN]
        return Counter((row[key] or "").strip().upper() for row in reader)


def load(directory: Path) -> tuple[Path, Counter[str]] | None:
    """Load the newest scan in a directory, or None when there is none."""
    csv_path = newest_csv(directory)
    if csv_path is None:
        return None
    return csv_path, count_statuses(csv_path)


def print_scan(title: str, scan: tuple[Path, Counter[str]] | None) -> None:
    print(f"{title}")
    if scan is None:
        print("  no scan found")
        return
    path, counts = scan
    print(f"  file:   {path.name}")
    for status in ("PASS", "FAIL", "MANUAL"):
        print(f"  {status:<7} {counts.get(status, 0)}")


def main(argv: list[str]) -> int:
    reports = Path(argv[1]) if len(argv) > 1 else Path(__file__).resolve().parents[1] / "reports"

    try:
        before = load(reports / "before")
        after = load(reports / "after")
    except (OSError, ValueError) as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 1

    print_scan("BEFORE", before)
    print()
    print_scan("AFTER", after)

    if before and after:
        fixed = before[1].get("FAIL", 0) - after[1].get("FAIL", 0)
        print()
        print(f"Failed checks fixed: {fixed}")
        print(f'Resume line number:  "Fixed {fixed} failed controls."')

    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
