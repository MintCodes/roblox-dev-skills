#!/usr/bin/env python3
"""Search and fetch Roblox Creator docs as clean Markdown.

Roblox serves every documentation page twice: HTML at the normal URL and
Markdown at the same URL plus `.md`. There is a semantic search endpoint at
/docs/api/search that returns the exact Markdown URL for a plain-language
question. This script wraps both so an agent never has to guess a path.

Usage:
  python roblox_docs.py search "how do I make a particle emitter fade out"
  python roblox_docs.py search "datastore session locking" --limit 8
  python roblox_docs.py get https://create.roblox.com/docs/en-us/effects/particle-emitters.md
  python roblox_docs.py get effects/particle-emitters --grep Lifetime
  python roblox_docs.py best-practices --grep DataStore
  python roblox_docs.py deprecated --grep Humanoid

No API key. Public endpoints only. Standard library only.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
import urllib.error
import urllib.parse
import urllib.request

BASE = "https://create.roblox.com"
SEARCH = BASE + "/docs/api/search"
BEST = BASE + "/docs/best-practices.json"
DEPRECATED = BASE + "/docs/reference/engine/deprecated.md"
UA = {"User-Agent": "roblox-dev-skills/1.0 (docs helper)"}


def fetch(url: str, timeout: int = 30) -> str:
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read().decode("utf-8", "replace")


def search(query: str, limit: int = 5) -> list[dict]:
    url = SEARCH + "?q=" + urllib.parse.quote_plus(query)
    data = json.loads(fetch(url))
    if "error" in data:
        raise SystemExit(f"search error: {data['error']}\nusage: {data.get('usage')}")
    out = []
    for item in data.get("results", [])[:limit]:
        out.append(
            {
                "title": item.get("title"),
                "summary": item.get("summary", "").strip()[:300],
                "url": item.get("url"),
            }
        )
    return out


def normalise(path: str) -> str:
    """Accept a full URL, a /docs path, or a bare docs path and return a .md URL."""
    if path.startswith("http"):
        url = path
    elif path.startswith("/docs"):
        url = BASE + path
    else:
        url = BASE + "/docs/en-us/" + path.lstrip("/")
    if not url.endswith(".md"):
        url += ".md"
    return url


def strip_front_matter(text: str) -> tuple[dict, str]:
    meta: dict = {}
    if text.startswith("---"):
        parts = text.split("---", 2)
        if len(parts) == 3:
            for line in parts[1].splitlines():
                if ":" in line:
                    k, v = line.split(":", 1)
                    meta[k.strip()] = v.strip().strip('"')
            return meta, parts[2].lstrip("\n")
    return meta, text


def grep(text: str, pattern: str, context: int = 1) -> str:
    lines = text.splitlines()
    rx = re.compile(pattern, re.I)
    keep: set[int] = set()
    for i, line in enumerate(lines):
        if rx.search(line):
            for j in range(max(0, i - context), min(len(lines), i + context + 1)):
                keep.add(j)
    if not keep:
        return f"(no line matched {pattern!r})"
    out, last = [], -2
    for i in sorted(keep):
        if i != last + 1:
            out.append("...")
        out.append(lines[i])
        last = i
    return "\n".join(out)


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)

    s = sub.add_parser("search", help="semantic search over all Roblox docs")
    s.add_argument("query")
    s.add_argument("--limit", type=int, default=5)

    g = sub.add_parser("get", help="fetch a page as Markdown")
    g.add_argument("path", help="full URL, /docs path, or bare path such as effects/particle-emitters")
    g.add_argument("--grep", help="only print matching lines")
    g.add_argument("--max-chars", type=int, default=20000)

    b = sub.add_parser("best-practices", help="current API guidance JSON")
    b.add_argument("--grep")
    b.add_argument("--max-chars", type=int, default=20000)

    d = sub.add_parser("deprecated", help="deprecated engine API inventory")
    d.add_argument("--grep")
    d.add_argument("--max-chars", type=int, default=20000)

    a = p.parse_args()
    url = None
    try:
        if a.cmd == "search":
            for item in search(a.query, a.limit):
                print(f"{item['title']}\n  {item['url']}\n  {item['summary']}\n")
            return 0
        if a.cmd == "get":
            url = normalise(a.path)
            text = fetch(url)
            meta, body = strip_front_matter(text)
            if meta:
                print(f"# source: {url}\n# last_updated: {meta.get('last_updated', 'unknown')}\n")
            print(grep(body, a.grep) if a.grep else body[: a.max_chars])
            return 0
        if a.cmd == "best-practices":
            text = fetch(BEST)
            print(grep(text, a.grep) if a.grep else text[: a.max_chars])
            return 0
        if a.cmd == "deprecated":
            text = fetch(DEPRECATED)
            _, body = strip_front_matter(text)
            print(grep(body, a.grep) if a.grep else body[: a.max_chars])
            return 0
    except urllib.error.HTTPError as e:
        print(f"HTTP {e.code} for {url or a}", file=sys.stderr)
        print("A 404 means the path is wrong, not that the topic is undocumented. Search instead.", file=sys.stderr)
        return 2
    except urllib.error.URLError as e:
        print(f"network error: {e.reason}", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
