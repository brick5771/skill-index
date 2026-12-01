# skill-index

[![CI](https://github.com/brick5771/skill-index/actions/workflows/ci.yml/badge.svg)](https://github.com/brick5771/skill-index/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![skills.sh](https://img.shields.io/badge/skills.sh-00--skill--index-0f766e)](https://www.skills.sh/brick5771/skill-index/00-skill-index)

[English](README.md)

給 Google Antigravity、Claude Code、Codex、Gemini CLI 用的本機技能總目錄與置頂路由器（`00-skill-index`）。它會把你硬碟裡裝過的所有 Skill 抄成一份總表，連被系統上下文上限隱藏的技能都找得回來；開工前還會先問你要不要開啟相關技能，同意後再照路徑載入。

*非官方社群工具，與 Google 無關。*

## 解決什麼痛點

裝了四、五十個 Skill 再加上幾個外掛之後，AI 啟動時的技能清單會撞到字數上限，多出來的技能會被系統直接藏起來。

接著就會遇到兩個很煩的狀況：
- **被藏起來的技能形同白裝**：Agent 看不到它的簡介，遇到對的任務也完全不會想到要觸發。
- **自己也會忘記曾經裝過**：過兩週要做某件事，明明之前裝過超好用的技能，卻完全想不起來它的名字。

## `skill-index` 怎麼處理

| 沒裝 `skill-index` | 裝了 `skill-index` 之後 |
|---|---|
| 技能裝太多超過上限，排後面的直接被系統隱藏 | 腳本掃描硬碟裡每一個 `SKILL.md` 寫成 `references/catalog.md`，一個都不漏 |
| 自己要背裝過哪些技能、叫什麼名字 | 收到具體任務前，Agent 會先查 `catalog.md`，看到用得到的會主動問你要不要開 |
| 普通路由技能放久了也可能被擠出清單 | 用 `00-` 開頭強制置頂排在清單第 1 位，再搭 `GEMINI.md` 3 行常駐規則雙重保險 |
| 被隱藏的技能放在硬碟裡生灰塵 | 你說「要」之後，Agent 直接依 `catalog.md` 記錄的路徑把那份 `SKILL.md` 讀出來執行 |

## 實際用起來長怎樣

假設你裝了 60 個技能，其中 `stop-slop` 因為超過上限被系統暫時隱藏了：

> **你**：幫我改寫這篇發表貼文，不要有很重的 AI 味。
>
> **Agent**：*(先讀 `references/catalog.md`，找到被隱藏的 `stop-slop`)*
> 你有裝 `stop-slop` 技能（專門移除常見 AI 寫作腔調並附檢查表），要幫你開啟來潤稿嗎？
>
> **你**：好。
>
> **Agent**：*(直接照路徑讀取 `~/.gemini/config/skills/stop-slop/SKILL.md` 並套用規則幫你改寫)*

## 安裝方式

### 用 `npx skills` 一行安裝

**Google Antigravity（全域）：**
```bash
npx skills add brick5771/skill-index -a antigravity -g
```

**Claude Code、Codex、Cursor、Gemini CLI（全域）：**
```bash
npx skills add brick5771/skill-index -g
```

### 手動安裝

把 [`skills/00-skill-index/`](skills/00-skill-index/) 整個資料夾複製到對應工具的全域技能目錄：

| 工具 | 全域技能目錄 | 常駐規則檔 |
|---|---|---|
| Google Antigravity | `~/.gemini/config/skills/` | `~/.gemini/config/GEMINI.md` |
| Gemini CLI | `~/.gemini/skills/` | `~/.gemini/GEMINI.md` |
| Claude Code | `~/.claude/skills/` | `~/.claude/CLAUDE.md` |
| Codex CLI | `~/.agents/skills/` | `~/.codex/AGENTS.md` |

## 設定步驟（2 步完成）

### 1. 掃描產生 `references/catalog.md`

裝好後跑一次腳本，之後每當新裝或刪除技能時再重跑即可：

**Windows（PowerShell）：**
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.gemini\config\skills\00-skill-index\scripts\update-catalog.ps1"
```

**macOS / Linux：**
```bash
sh "$HOME/.gemini/config/skills/00-skill-index/scripts/update-catalog.sh"
```

想連同某個專案裡的 `.agent/skills/` 或 `.agents/skills/` 一起收進目錄：

```powershell
# Windows
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.gemini\config\skills\00-skill-index\scripts\update-catalog.ps1" -ProjectRoot "C:\你的專案路徑"
```

```bash
# macOS / Linux
sh "$HOME/.gemini/config/skills/00-skill-index/scripts/update-catalog.sh" --project "/你的專案路徑"
```

如果你是用其他工具的技能資料夾（例如 `~/.claude/skills`），加上 `-SkillsDir "<路徑>"`（PowerShell）或 `--skills-dir "<路徑>"`（Shell）即可。

### 2. 貼上 3 行常駐規則

把 [rules/GEMINI-snippet.md](rules/GEMINI-snippet.md) 裡的 3 行規則貼到你的全域規則檔（Antigravity 是 `~/.gemini/config/GEMINI.md`）。全域規則不受技能上限影響，每次開新對話都會生效。

## 產出的 `catalog.md` 範例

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

## 隱私與環境需求

- **零外部依賴**：Windows 用內建 PowerShell，macOS / Linux 用 `sh` + `awk`，不用額外裝 Python 或 Node 套件。
- **純本機運作**：只讀你本機 `SKILL.md` 的標題與簡介，寫成一張 Markdown 表，不會上傳任何資料。

## 授權

[MIT](LICENSE)
