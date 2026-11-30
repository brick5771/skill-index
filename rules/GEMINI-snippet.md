# Always-on rule snippet (GEMINI.md / AGENTS.md / CLAUDE.md)

Paste the block below into your global rules file (for Antigravity: `~/.gemini/config/GEMINI.md`) so the agent checks your full catalog even when your skill list overflows the startup budget.

```markdown
# Skill Index Check (00-skill-index)

- Before starting a concrete task where the user has not named a skill, read `~/.gemini/config/skills/00-skill-index/references/catalog.md` to check all installed skills on disk (including any hidden by context budget limits).
- If an installed skill fits the task, state what it does in one sentence and ask the user if they want to load it. Once they confirm, read that skill's `SKILL.md` by its path from the catalog and follow it.
- After installing, editing, or removing any skill, rerun `00-skill-index/scripts/update-catalog.ps1` (Windows) or `update-catalog.sh` (macOS/Linux) to refresh `catalog.md`.
```

*(If you use Claude Code, Codex, or Gemini CLI instead of Antigravity, swap `~/.gemini/config/skills/` for your tool's global skills folder.)*
