#!/usr/bin/env python3
"""Validate every SKILL.md in the repository.

Checks, for each `skills/<dir>/SKILL.md`:
  * the file exists and has a YAML frontmatter block delimited by `---`
  * required fields `name` and `description` are present and non-empty
  * `name` is lowercase/hyphen-separated and matches the directory name

Uses only the Python standard library (no PyYAML dependency), parsing the
simple `key: value` frontmatter these skills use.

Exit code 0 if all skills are valid, 1 otherwise.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

NAME_PATTERN = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
REQUIRED_FIELDS = ("name", "description")

REPO_ROOT = Path(__file__).resolve().parent.parent
SKILLS_DIR = REPO_ROOT / "skills"


def parse_frontmatter(text: str) -> dict[str, str] | None:
    """Return frontmatter key/value pairs, or None if no valid block exists."""
    lines = text.splitlines()
    if not lines or lines[0].strip() != "---":
        return None
    fields: dict[str, str] = {}
    for i in range(1, len(lines)):
        line = lines[i]
        if line.strip() == "---":
            return fields
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        if ":" not in line:
            continue
        key, value = line.split(":", 1)
        fields[key.strip()] = value.strip().strip('"').strip("'")
    # No closing delimiter found.
    return None


def validate_skill(skill_md: Path) -> list[str]:
    """Return a list of error messages for a single SKILL.md (empty if valid)."""
    errors: list[str] = []
    dir_name = skill_md.parent.name
    text = skill_md.read_text(encoding="utf-8")

    fields = parse_frontmatter(text)
    if fields is None:
        return [f"{skill_md}: missing or malformed YAML frontmatter (`---` block)."]

    for field in REQUIRED_FIELDS:
        if not fields.get(field):
            errors.append(f"{skill_md}: missing or empty required field '{field}'.")

    name = fields.get("name", "")
    if name:
        if not NAME_PATTERN.match(name):
            errors.append(
                f"{skill_md}: name '{name}' must be lowercase, hyphen-separated "
                f"(pattern {NAME_PATTERN.pattern})."
            )
        if name != dir_name:
            errors.append(
                f"{skill_md}: name '{name}' does not match directory '{dir_name}'."
            )
    return errors


def main() -> int:
    if not SKILLS_DIR.is_dir():
        print(f"error: skills directory not found at {SKILLS_DIR}")
        return 1

    skill_files = sorted(SKILLS_DIR.glob("*/SKILL.md"))

    # Flag skill directories that are missing a SKILL.md entirely.
    all_errors: list[str] = []
    for child in sorted(p for p in SKILLS_DIR.iterdir() if p.is_dir()):
        if not (child / "SKILL.md").is_file():
            all_errors.append(f"{child}: directory has no SKILL.md.")

    for skill_md in skill_files:
        all_errors.extend(validate_skill(skill_md))

    if all_errors:
        print("Skill validation FAILED:\n")
        for err in all_errors:
            print(f"  - {err}")
        print(f"\n{len(all_errors)} problem(s) found.")
        return 1

    print(f"All {len(skill_files)} skill(s) valid.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
