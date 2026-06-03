# unserious-skills

A collection of **AI agent skills** in the [Anthropic / Claude Agent Skills](https://docs.claude.com/en/docs/agents-and-tools/agent-skills/overview)
format. Each skill is a self-contained folder with a `SKILL.md` file that an
agent can discover and invoke. The skills here lean playful — but the structure
is the real, portable Agent Skills convention.

## What is a skill?

A skill is a directory containing a `SKILL.md` file with YAML frontmatter and a
Markdown body. The frontmatter tells an agent **what the skill is** and **when
to use it**; the body contains the instructions, workflow, or reference material
the agent loads when the skill is invoked.

```markdown
---
name: skill-name
description: One sentence on what it does and when to use it.
---

# Skill Name

Instructions, steps, or reference content the agent uses here.
```

### Required frontmatter fields

| Field         | Rules                                                                 |
| ------------- | --------------------------------------------------------------------- |
| `name`        | Lowercase, hyphen-separated (`^[a-z0-9]+(-[a-z0-9]+)*$`). Must match the skill's directory name. |
| `description` | Non-empty single line. State what the skill does **and** when to use it. |

Supporting files (scripts, templates, reference docs) may live alongside
`SKILL.md` in the skill's directory.

## Repository layout

```
unserious-skills/
├── template.md                # starting point for a new SKILL.md
├── skills/
│   └── <skill-name>/
│       └── SKILL.md
├── scripts/
│   ├── validate_skills.py     # validates every SKILL.md
│   └── install_skills.sh      # installs skills into a global skills dir
└── .github/workflows/
    └── validate.yml           # CI runs the validator on push/PR
```

## Adding a skill

1. Create a directory: `skills/<your-skill-name>/`.
2. Copy [`template.md`](template.md) to `skills/<your-skill-name>/SKILL.md` and
   fill it in (`name` must match the directory).
3. Run the validator:
   ```bash
   python3 scripts/validate_skills.py
   ```
4. Open a pull request. CI runs the same validator automatically.

See [CONTRIBUTING.md](CONTRIBUTING.md) for full conventions.

## Installing skills

Install one or all skills into a global skills directory with
[`scripts/install_skills.sh`](scripts/install_skills.sh). Choose the target
agent with `--target` (`claude` → `~/.claude/skills`, `copilot` →
`~/.copilot/skills`):

```bash
# List available skills
./scripts/install_skills.sh --list

# Install everything for Claude (default target)
./scripts/install_skills.sh --all

# Install specific skills for Copilot
./scripts/install_skills.sh --target copilot exorcise

# Preview without copying
./scripts/install_skills.sh --all --dry-run
```

Use `--force` to overwrite an existing install, `--dest <dir>` for a custom
destination, and `--help` for all options.

## Available skills

| Skill | Description |
| ----- | ----------- |
| [`exorcise`](skills/exorcise/SKILL.md) | Come up with creative message to prevent getting ghosted by someone in the dating scene. |

## License

[MIT](LICENSE)
