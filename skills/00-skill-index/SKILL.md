---
name: 00-skill-index
description: >-
  Keeps a local index of every installed skill on disk, including skills hidden by context budget limits.
  Checks the catalog before starting a task, asks the user whether to load a matching skill, and reads
  that SKILL.md directly by path after confirmation.
---

# 00-skill-index

The `00-` prefix pins this skill at the top of alphabetically sorted skill lists so context budget truncation does not drop it.

## Workflow

### 1. Check the catalog before starting a task
When the user asks for a concrete task and has not named a skill, read `references/catalog.md` in this skill's directory. That file lists every installed skill on disk, including skills hidden from the startup list.

Skip this step for small talk, quick factual questions, or requests where the user already named the skill.

### 2. Ask before loading
When one to three entries in `references/catalog.md` fit the request:
- Tell the user the skill name and what it does in one sentence.
- Ask if they want to turn it on for this task.
- If multiple installed skills overlap, list the options and let the user pick.

If the user already named the skill, skip the confirmation and load it directly.

### 3. Load by path
Once the user agrees, open the exact `SKILL.md` path listed in `references/catalog.md` with your file reader tool and follow its instructions.

### 4. Keep the catalog current
After installing, editing, or removing any skill, run the indexer script in this skill's `scripts/` folder:

**Windows (PowerShell):**
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<skill-dir>\scripts\update-catalog.ps1"
```

**macOS / Linux:**
```bash
sh "<skill-dir>/scripts/update-catalog.sh"
```

Pass `-ProjectRoot "<repo>"` (PowerShell) or `--project "<repo>"` (Shell) to include project-scoped `.agent/skills/` and `.agents/skills/` directories in the same catalog.
