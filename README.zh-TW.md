# skill-index

[English](README.md)

幫你把本機裝過的所有 Agent Skill 抄成一份總目錄的小工具，主要給 Google Antigravity 用，也相容其他支援 `SKILL.md` 規格的 AI 編輯器。

*非官方社群工具，與 Google 無關。*

## 為什麼做這個

Skill 和外掛越裝越多之後，AI 啟動時的技能清單會撞到上下文上限。超過的部分會被系統直接藏起來，久了連你自己都會忘記曾經裝過哪些工具，Agent 更不會主動拿來用。

`skill-index` 用兩個做法解決這件事：

1. **命名為 `00-skill-index` 強制置頂**：技能清單按字母排序，`00-` 會固定排在第一位，不會被從尾端切掉。
2. **本機腳本掃出 `references/catalog.md`**：直接掃硬碟裡所有已安裝的 `SKILL.md`（不管系統有沒有藏起來），整理成一張精簡表格，記下名稱、一句話用途和檔案路徑。

再搭配 3 行常駐規則放進全域 `GEMINI.md`（或 `AGENTS.md`、`CLAUDE.md`）。以後開工前，Agent 會先查一次 `catalog.md`，看到相關的技能會先問你要不要開，你點頭後再照路徑把那份 `SKILL.md` 讀出來跑。

## 安裝方式

### 用 `npx skills` 安裝

```bash
npx skills add brick5771/skill-index -a antigravity -g
```

如果用的是其他工具（Claude Code、Codex、Cursor、Gemini CLI）：

```bash
npx skills add brick5771/skill-index -g
```

### 手動安裝（Antigravity）

把 `skills/00-skill-index/` 整個資料夾複製到 `~/.gemini/config/skills/00-skill-index/` 即可。

## 設定步驟

### 1. 產生你的技能總目錄

**Windows（PowerShell）：**
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.gemini\config\skills\00-skill-index\scripts\update-catalog.ps1"
```

**macOS / Linux：**
```bash
sh "$HOME/.gemini/config/skills/00-skill-index/scripts/update-catalog.sh"
```

想順便把某個專案裡的 `.agent/skills/` 或 `.agents/skills/` 一起收錄進來：

```powershell
# Windows
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.gemini\config\skills\00-skill-index\scripts\update-catalog.ps1" -ProjectRoot "C:\你的專案路徑"
```

```bash
# macOS / Linux
sh "$HOME/.gemini/config/skills/00-skill-index/scripts/update-catalog.sh" --project "/你的專案路徑"
```

### 2. 加上常駐規則

把 [rules/GEMINI-snippet.md](rules/GEMINI-snippet.md) 裡的 3 行規則貼進 `~/.gemini/config/GEMINI.md`（或其他工具的全域規則檔）。全域規則不受技能上限影響，開新對話都會生效。

## 特色說明

- **零依賴**：Windows 用內建 PowerShell，macOS / Linux 用 `sh` + `awk`，不用另外裝套件。
- **純本機運作**：只讀本機檔案並產出一份 Markdown 表格，不會把任何資料傳出去。
- **隨時更新**：以後新裝或刪掉 skill 後，重跑一次腳本就會原地覆蓋更新 `catalog.md`。

## 授權

[MIT](LICENSE)
