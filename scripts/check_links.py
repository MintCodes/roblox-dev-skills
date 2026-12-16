#!/usr/bin/env python3
"""Check every external link in the markdown files of this repo.

Usage:
  python3 scripts/check_links.py            # README, RESOURCES, docs, skills
  python3 scripts/check_links.py --quick    # skip skills/ (slowest)
  python3 scripts/check_links.py --only RESOURCES.md

Uses HEAD first, falls back to GET with a byte range for servers that reject
HEAD. Treats 403 and 429 as warnings, because some sites block bots and a bot
block is not a dead link. Writes a CSV report to scripts/link-report.csv.

No dependencies. Standard library only.
"""

from __future__ import annotations

import argparse
import csv
import os
import re
import sys
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
UA = "Mozilla/5.0 (compatible; roblox-dev-skills link checker)"
TIMEOUT = 20
BOT_BLOCK = {403, 405, 429, 999}
SKIP_HOSTS = {"localhost", "127.0.0.1"}


def markdown_files(quick: bool, only: str | None) -> list[str]:
    if only:
        return [os.path.join(ROOT, only)]
    out = []
    for base, dirs, files in os.walk(ROOT):
        dirs[:] = [d for d in dirs if d not in {".git", "node_modules", ".obsidian"}]
        if quick and os.path.basename(base) == "skills":
            dirs[:] = []
            continue
        for name in files:
            if name.endswith(".md"):
                out.append(os.path.join(base, name))
    return sorted(out)


def extract(path: str) -> list[str]:
    text = open(path, encoding="utf-8", errors="replace").read()
    urls = set(re.findall(r"\]\((https?://[^)\s]+)\)", text))
    urls |= set(re.findall(r"(?<!\()(https?://[^\s<>)\]]+)", text))
    cleaned = []
    for url in urls:
        url = url.rstrip(".,;:`'\"")
        host = re.sub(r"^https?://", "", url).split("/")[0]
        if host in SKIP_HOSTS:
            continue
        cleaned.append(url)
    return sorted(cleaned)


def probe(url: str) -> tuple[str, int, str]:
    for method in ("HEAD", "GET"):
        req = urllib.request.Request(url, headers={"User-Agent": UA}, method=method)
        if method == "GET":
            req.add_header("Range", "bytes=0-512")
        try:
            with urllib.request.urlopen(req, timeout=TIMEOUT) as r:
                return url, r.status, ""
        except urllib.error.HTTPError as e:
            if method == "HEAD":
                continue
            return url, e.code, e.reason or ""
        except Exception as e:  # noqa: BLE001 - network errors vary
            if method == "HEAD":
                continue
            return url, 0, type(e).__name__
    return url, 0, "unreachable"


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("--quick", action="store_true")
    p.add_argument("--only")
    p.add_argument("--workers", type=int, default=16)
    args = p.parse_args()

    files = markdown_files(args.quick, args.only)
    per_file: dict[str, list[str]] = {}
    all_urls: set[str] = set()
    for path in files:
        urls = extract(path)
        per_file[path] = urls
        all_urls.update(urls)
    print(f"{len(files)} files, {len(all_urls)} unique urls")

    with ThreadPoolExecutor(max_workers=args.workers) as pool:
        results = {row[0]: row for row in pool.map(probe, sorted(all_urls))}

    dead = [(u, c, r) for u, (_, c, r) in results.items() if not (200 <= c < 400) and c not in BOT_BLOCK]
    blocked = [(u, c) for u, (_, c, _) in results.items() if c in BOT_BLOCK]

    report = os.path.join(ROOT, "scripts", "link-report.csv")
    with open(report, "w", newline="", encoding="utf-8") as fh:
        writer = csv.writer(fh)
        writer.writerow(["url", "status", "note"])
        for url, (_, code, note) in sorted(results.items()):
            writer.writerow([url, code, note])

    for url, code, note in sorted(dead):
        print(f"DEAD {code or 'ERR'} {url} {note}")
    for url, code in sorted(blocked):
        print(f"BLOCKED {code} {url}")
    print(f"\n{len(dead)} dead, {len(blocked)} blocked by bot protection, report: {report}")
    return 1 if dead else 0


if __name__ == "__main__":
    raise SystemExit(main())
