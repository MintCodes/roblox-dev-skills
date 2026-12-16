#!/usr/bin/env python3
"""Validate the skills in this repository.

Checks, per skill:
  - YAML frontmatter exists and parses as key/value lines
  - `name` is present and equals the folder name
  - `description` is present, under 1024 characters, and carries a trigger
  - a `## When to use` section exists
  - the file is under 600 lines (longer is a sign it should use references/)
Also checks:
  - every skills/<slug>/ is listed in README.md
  - every relative markdown link in README.md and docs/ resolves on disk
  - no duplicate skill names

Exit code 1 on errors, 0 with warnings otherwise. No dependencies.
"""

from __future__ import annotations

import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SKILLS = os.path.join(ROOT, "skills")
MAX_DESCRIPTION = 1024
MAX_LINES = 600

errors: list[str] = []
warnings: list[str] = []


def frontmatter(text: str) -> dict[str, str] | None:
    if not text.startswith("---"):
        return None
    parts = text.split("---", 2)
    if len(parts) < 3:
        return None
    data: dict[str, str] = {}
    for line in parts[1].splitlines():
        if not line.strip() or line.startswith(" ") or line.startswith("#"):
            continue
        if ":" not in line:
            continue
        key, value = line.split(":", 1)
        data[key.strip()] = value.strip().strip('"').strip("'")
    return data


def check_skill(folder: str) -> None:
    path = os.path.join(SKILLS, folder, "SKILL.md")
    if not os.path.isfile(path):
        errors.append(f"{folder}: missing SKILL.md")
        return
    text = open(path, encoding="utf-8").read()
    lines = text.count("\n") + 1
    meta = frontmatter(text)
    if meta is None:
        errors.append(f"{folder}: missing or malformed frontmatter")
        return
    name = meta.get("name", "")
    if not name:
        errors.append(f"{folder}: frontmatter has no name")
    elif name != folder:
        errors.append(f"{folder}: name '{name}' does not match folder")
    description = meta.get("description", "")
    if not description:
        errors.append(f"{folder}: frontmatter has no description")
    else:
        if len(description) > MAX_DESCRIPTION:
            errors.append(f"{folder}: description {len(description)} chars, over {MAX_DESCRIPTION}")
        if not re.search(r"(use when|use before|use after|triggers? on|use for)", description, re.I):
            warnings.append(f"{folder}: description has no explicit trigger phrase")
    body = text.split("---", 2)[2] if text.count("---") >= 2 else text
    if not re.search(r"^##\s+When to use", body, re.I | re.M):
        errors.append(f"{folder}: no '## When to use' section")
    if lines > MAX_LINES:
        warnings.append(f"{folder}: {lines} lines, consider references/ for detail")
    for target in re.findall(r"\]\((?!https?://|#)([^)]+)\)", text):
        target = target.split("#")[0].strip()
        if not target:
            continue
        resolved = os.path.normpath(os.path.join(os.path.dirname(path), target))
        if not os.path.exists(resolved):
            errors.append(f"{folder}: broken relative link {target}")


def check_readme() -> None:
    readme_path = os.path.join(ROOT, "README.md")
    readme = open(readme_path, encoding="utf-8").read()
    for folder in sorted(os.listdir(SKILLS)):
        if not os.path.isdir(os.path.join(SKILLS, folder)):
            continue
        if folder not in readme:
            errors.append(f"README.md does not mention skill '{folder}'")
    for target in re.findall(r"\]\((?!https?://|#)([^)]+)\)", readme):
        target = target.split("#")[0].strip()
        if not target:
            continue
        if not os.path.exists(os.path.join(ROOT, target)):
            errors.append(f"README.md broken link {target}")
    claimed = re.search(r"[Tt]wenty-?\w*|\b(\d+)\s+(?:detailed\s+)?skills", readme)
    if claimed and claimed.group(1):
        actual = len([d for d in os.listdir(SKILLS) if os.path.isdir(os.path.join(SKILLS, d))])
        if int(claimed.group(1)) != actual:
            errors.append(f"README claims {claimed.group(1)} skills, tree has {actual}")


def check_docs() -> None:
    docs = os.path.join(ROOT, "docs")
    if not os.path.isdir(docs):
        return
    for name in sorted(os.listdir(docs)):
        if not name.endswith(".md"):
            continue
        path = os.path.join(docs, name)
        text = open(path, encoding="utf-8").read()
        for target in re.findall(r"\]\((?!https?://|#)([^)]+)\)", text):
            target = target.split("#")[0].strip()
            if not target:
                continue
            if not os.path.exists(os.path.normpath(os.path.join(docs, target))):
                errors.append(f"docs/{name}: broken link {target}")


def main() -> int:
    if not os.path.isdir(SKILLS):
        print("no skills directory", file=sys.stderr)
        return 1
    folders = sorted(d for d in os.listdir(SKILLS) if os.path.isdir(os.path.join(SKILLS, d)))
    for folder in folders:
        check_skill(folder)
    check_readme()
    check_docs()

    for warning in warnings:
        print(f"WARN  {warning}")
    for error in errors:
        print(f"ERROR {error}")
    print(f"\n{len(folders)} skills checked, {len(errors)} errors, {len(warnings)} warnings")
    return 1 if errors else 0


if __name__ == "__main__":
    raise SystemExit(main())
