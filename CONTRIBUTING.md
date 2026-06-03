# Contributing to unserious-skills

Thanks for adding a skill! Keep things consistent by following these conventions.

## Skill structure

- Each skill lives in its own directory under `skills/`.
- The directory **must** contain a `SKILL.md` file.
- The directory name **must** match the `name` field in the frontmatter.
- Optional supporting files (scripts, templates, reference docs) may live in the
  same directory.

## `SKILL.md` frontmatter

`SKILL.md` must start with a YAML frontmatter block delimited by `---`:

```markdown
---
name: my-skill
description: What the skill does and when an agent should use it.
---

# My Skill

Body content...
```

### Rules

| Field         | Requirement                                                              |
| ------------- | ------------------------------------------------------------------------ |
| `name`        | Required. Lowercase, hyphen-separated (`^[a-z0-9]+(-[a-z0-9]+)*$`). Must equal the directory name. |
| `description` | Required. Single, non-empty line. Describe **what** it does and **when** to use it. |

## Writing a good skill

- **Be specific in `description`.** Agents match skills to tasks using this
  field — say both what it does and when to use it.
- **Keep the body actionable.** Prefer clear steps, checklists, or reference
  material over prose.
- **Self-contained.** Reference supporting files by relative path.

## Before opening a PR

1. Run the validator and make sure it passes:
   ```bash
   python3 scripts/validate_skills.py
   ```
2. Update the "Available skills" table in [README.md](README.md) if you added a skill.
3. Keep one skill per pull request when possible.

## Naming

- Use descriptive, lowercase, hyphenated names: `coin-flip-decider`, not `CoinFlip`.
- Avoid spaces, underscores, or capital letters in directory and `name` values.
