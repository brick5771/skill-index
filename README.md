# skill-index

[繁體中文](README.zh-TW.md)

A small local index for your installed agent skills, built for Google Antigravity and compatible with any Agent Skills tool.

*Unofficial community skill. Not affiliated with Google.*

## Why I built this

Install a few dozen skills and plugins, and your coding agent hits its startup skill budget. Once it crosses that limit, the client hides the extra skills from the prompt. You forget you installed them, and the agent never thinks to load them.

`skill-index` fixes that with two pieces:

1. **A pinned skill named `00-skill-index`.** Skill lists sort alphabetically, so `00-` stays at the top instead of getting cut off at the end.
2. **A local script that writes `references/catalog.md`.** It scans every `SKILL.md` on disk, including hidden ones, and saves a compact table of names, short descriptions, and file paths.

Pair that with three lines in your global rules file (`GEMINI.md`, `AGENTS.md`, or `CLAUDE.md`). Before starting a task, the agent checks `catalog.md`, asks if you want to turn on a matching skill, and opens that `SKILL.md` by path once you say yes.

## Install

### Using `npx skills`

```bash
npx skills add brick5771/skill-index -a antigravity -g
```

For other tools (Claude Code, Codex, Cursor, Gemini CLI):

```bash
npx skills add brick5771/skill-index -g
```

### Manual install (Antigravity)

Copy `skills/00-skill-index/` into `~/.gemini/config/skills/00-skill-index/`.

## Setup

### 1. Build your catalog

**Windows (PowerShell):**
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.gemini\config\skills\00-skill-index\scripts\update-catalog.ps1"
```

**macOS / Linux:**
```bash
sh "$HOME/.gemini/config/skills/00-skill-index/scripts/update-catalog.sh"
```

To include project-level `.agent/skills/` or `.agents/skills/` as well:

```powershell
# Windows
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.gemini\config\skills\00-skill-index\scripts\update-catalog.ps1" -ProjectRoot "C:\path\to\project"
```

```bash
# macOS / Linux
sh "$HOME/.gemini/config/skills/00-skill-index/scripts/update-catalog.sh" --project "/path/to/project"
```

### 2. Add the always-on rule

Copy the 3-line block from [rules/GEMINI-snippet.md](rules/GEMINI-snippet.md) into `~/.gemini/config/GEMINI.md` (or your agent's global instruction file). Global rules stay loaded regardless of how many skills you install.

## What `catalog.md` looks like

```markdown
| Skill | Scope | Description | Path |
|---|---|---|---|
| `graphify` | global | Turn any folder of files into a persistent knowledge graph... | `~/.gemini/config/skills/graphify/SKILL.md` |
| `stop-slop` | global | Remove AI writing patterns from prose... | `~/.gemini/config/skills/stop-slop/SKILL.md` |
```

## Notes

- Zero dependencies. The Windows script runs on built-in PowerShell; the macOS/Linux script uses `sh` and `awk`.
- The scripts read files locally and write one markdown table. Nothing leaves your machine.
- Rerunning the script after adding or deleting skills updates `catalog.md` in place.

## License

[MIT](LICENSE)
