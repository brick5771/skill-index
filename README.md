# skill-index

[![CI](https://github.com/brick5771/skill-index/actions/workflows/ci.yml/badge.svg)](https://github.com/brick5771/skill-index/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![skills.sh](https://img.shields.io/badge/skills.sh-00--skill--index-0f766e)](https://www.skills.sh/brick5771/skill-index/00-skill-index)

[繁體中文](README.zh-TW.md)

A local skill catalog and pinned `00-skill-index` router for Google Antigravity, Claude Code, Codex, and Gemini CLI. It keeps track of every skill installed on your disk, catches skills hidden by context budget limits, and asks if you want to load one before starting a task.

*Unofficial community skill. Not affiliated with Google.*

## The problem

Install 40 or 50 skills (plus a few plugins), and your coding agent hits its startup skill budget. Once that happens, the client quietly hides the rest of your skills from the prompt.

Two headaches follow right away:
- **Hidden skills stop triggering.** The agent never sees their descriptions, so it acts as if you never installed them.
- **You forget what you have.** Three weeks later, you solve a task by hand when you already installed a dedicated skill for it.

## How `skill-index` fixes it

| Without `skill-index` | With `skill-index` |
|---|---|
| Overflow skills vanish when the startup list hits its character limit | `update-catalog` scans every `SKILL.md` on disk into `references/catalog.md`, so nothing disappears |
| You have to remember exact skill names and folders | Before starting a task, the agent checks `catalog.md` and asks if you want to load a matching skill |
| Even a normal router skill can get dropped at the end of the list | The `00-` prefix pins `00-skill-index` at #1 alphabetically, backed by a 3-line always-on rule in `GEMINI.md` |
| Hidden skills sit unused on disk | Once you say yes, the agent opens that skill's `SKILL.md` directly by file path |

## Real example

Say you have 60 skills installed and your client hid `stop-slop` to stay under its prompt budget:

> **You:** Rewrite this announcement so it does not sound robotic.
>
> **Agent:** *(reads `references/catalog.md` and finds `stop-slop`)*
> You have `stop-slop` installed (removes predictable AI writing patterns and checks prose against a rubric). Want me to load it for this draft?
>
> **You:** Yes.
>
> **Agent:** *(reads `~/.gemini/config/skills/stop-slop/SKILL.md` directly by path and edits your draft)*

## Install

### Using `npx skills`

**Google Antigravity (global):**
```bash
npx skills add brick5771/skill-index -a antigravity -g
```

**Claude Code, Codex, Cursor, Gemini CLI (global):**
```bash
npx skills add brick5771/skill-index -g
```

### Manual install

Copy [`skills/00-skill-index/`](skills/00-skill-index/) into your tool's global skills folder:

| Tool | Global skills folder | Always-on rules file |
|---|---|---|
| Google Antigravity | `~/.gemini/config/skills/` | `~/.gemini/config/GEMINI.md` |
| Gemini CLI | `~/.gemini/skills/` | `~/.gemini/GEMINI.md` |
| Claude Code | `~/.claude/skills/` | `~/.claude/CLAUDE.md` |
| Codex CLI | `~/.agents/skills/` | `~/.codex/AGENTS.md` |

## Setup (2 steps)

### 1. Generate `references/catalog.md`

Run the script once after installing, and rerun it whenever you add or remove skills.

**Windows (PowerShell):**
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.gemini\config\skills\00-skill-index\scripts\update-catalog.ps1"
```

**macOS / Linux:**
```bash
sh "$HOME/.gemini/config/skills/00-skill-index/scripts/update-catalog.sh"
```

Include project-level `.agent/skills/` and `.agents/skills/` at the same time:

```powershell
# Windows
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.gemini\config\skills\00-skill-index\scripts\update-catalog.ps1" -ProjectRoot "C:\path\to\project"
```

```bash
# macOS / Linux
sh "$HOME/.gemini/config/skills/00-skill-index/scripts/update-catalog.sh" --project "/path/to/project"
```

Using a different skills folder (such as `~/.claude/skills`)? Pass `-SkillsDir "<path>"` (PowerShell) or `--skills-dir "<path>"` (Shell).

### 2. Add the 3-line always-on rule

Copy the snippet in [rules/GEMINI-snippet.md](rules/GEMINI-snippet.md) into your global rules file (for Antigravity: `~/.gemini/config/GEMINI.md`). Global rules stay loaded on every conversation regardless of skill count, so the agent remembers to check `catalog.md` and ask before loading a skill.

## Sample `catalog.md` output

```markdown
# Installed Skills Catalog

- **Updated**: 2026-12-01 00:30:00
- **Total Tracked Skills** (excluding `00-skill-index`): 45

| Skill | Scope | Description | Path |
|---|---|---|---|
| `agency-agents` | global | Access 271 specialized AI expert personas across 18 divisions... | `~/.gemini/config/skills/agency-agents/SKILL.md` |
| `graphify` | global | Turn any folder of files into a persistent knowledge graph... | `~/.gemini/config/skills/graphify/SKILL.md` |
| `stop-slop` | global | Remove AI writing patterns from prose... | `~/.gemini/config/skills/stop-slop/SKILL.md` |
```

## Privacy and dependencies

- **Zero dependencies:** Runs on built-in PowerShell (Windows) or POSIX `sh` + `awk` (macOS/Linux). No Python, Node, or external APIs required.
- **100% local:** Reads frontmatter from your local `SKILL.md` files and writes one Markdown table. Nothing leaves your machine.

## License

[MIT](LICENSE)
