# DevPulse ⚡

> Turn every git commit into XP. Level up as you ship. Never lose track of what you built.

DevPulse is a global [Claude Code](https://claude.ai/code) agent that automatically logs your coding sessions to Notion, tracks your growth with XP and levels, maintains daily streaks, and unlocks achievement badges — all triggered by a single slash command from any project on your machine.

**Built for the [dev.to Notion MCP Challenge](https://dev.to/challenges/notion-2026-03-04).**

---

## What It Does

After every commit, type `/pulse-check` in Claude Code. DevPulse will:

1. **Analyze your git diff** — reads what you actually built, no manual input
2. **Rate the difficulty** (1–5) using a consistent rubric
3. **Write a session entry** to your Notion Master Dev Log with title, wins, stack, XP
4. **Update your DevPulse Profile** — streak, total XP, level, badges
5. **Return a gamer-style response** in the terminal

```
🎮 Video Ad Overlay System with Async Queue

⚡ +80 XP this session | 100 XP total

🏆 LEVEL UP! Apprentice → Junior Dev 🎉

🔥 Streak: 1 day

🏅 Badges Unlocked: First Flame 🔥

---
- Logged async-safe video ad overlay to Master Dev Log
- Profile updated: 2 total sessions, 100 XP, now sitting at Junior Dev
```

---

## How It Works

```
You type /pulse-check
        ↓
Claude reads ~/.claude/CLAUDE.md        (DevPulse identity + rules)
Claude reads ~/.claude/commands/pulse-check.md   (workflow steps)
        ↓
git rev-parse, git log, git diff        (what did you build?)
        ↓
Notion MCP → read DevPulse Profile      (current XP, streak, badges)
        ↓
Rate difficulty → compute XP → check badges → update level
        ↓
Notion MCP → write Master Dev Log row   (log the session)
Notion MCP → update DevPulse Profile    (save new state)
        ↓
🎮 Gamer response in terminal
```

No server. No database. No backend. Just Claude + Notion MCP + your git history. The entire state machine (XP, streaks, badges, levels) lives in your Notion workspace.

---

## Commands

| Command | What it does |
|---|---|
| `/pulse-check` | Log current session → XP, streak, badges, level |
| `/weekly-recap` | Generate a Notion recap page for the last 7 days |
| `/monthly-recap` | Generate a Notion recap page for the last 30 days |

All commands work in **any project folder** on your machine — no per-repo setup needed.

---

## Gamification

### XP & Levels

Every session earns XP based on difficulty. XP accumulates in your DevPulse Profile.

| Level | Title | Total XP |
|---|---|---|
| 1 | Apprentice | 0 |
| 2 | Junior Dev | 100 |
| 3 | Mid Engineer | 300 |
| 4 | Senior Dev | 600 |
| 5 | Staff Engineer | 1,000 |
| 6 | Principal | 1,500 |
| 7 | Architect | 2,500 |
| 8 | Distinguished | 4,000 |
| 9 | Fellow | 6,000 |
| 10 | Legendary Dev | 10,000 |

### Difficulty Rubric

Claude rates every session consistently using this rubric:

| Score | Criteria |
|---|---|
| 1 | Style changes, comments, typo fixes, config tweaks |
| 2 | Minor logic changes under 20 lines, simple bug fixes |
| 3 | New functions, moderate refactor, meaningful feature |
| 4 | New feature with multiple components, architecture change |
| 5 | Complex algorithm, security-critical, major system redesign |

### Achievement Badges

| Badge | Condition |
|---|---|
| 🔥 First Flame | First session ever logged |
| ⚡ Week Warrior | 7-day coding streak |
| 💎 Diamond Coder | 30-day coding streak |
| 🐛 Bug Slayer | First difficulty-5 session |
| 🏗️ Architect | 10 total sessions logged |
| 🚀 Launch Ready | 50 total sessions logged |
| 🌙 Midnight Coder | Session logged between 12am–4am |

---

## Prerequisites

- [Claude Code CLI](https://claude.ai/code) installed (`claude` in your terminal)
- A [Notion](https://notion.so) account
- A Notion integration token (from [notion.so/profile/integrations](https://notion.so/profile/integrations))

---

## Setup

### Step 1 — Create your Notion database

Create a database in Notion called **"Master Dev Log"** with these exact properties:

| Property | Type |
|---|---|
| Session Title | Title |
| Project | Select |
| Wins & Breakthroughs | Rich Text |
| Stack | Multi-select |
| Difficulty | Number |
| Growth XP | Formula: `if(empty(prop("Difficulty")), 0, prop("Difficulty") * 20)` |
| Date | Date |
| Badges Unlocked | Multi-select |
| Commit Hash | URL |

Then go to `...` → **Connections** → add your integration to this database.

### Step 2 — Connect Notion MCP to Claude Code

```bash
claude mcp add notion -e OPENAPI_MCP_HEADERS='{"Authorization": "Bearer ntn_YOUR_TOKEN_HERE"}' -- npx -y @notionhq/notion-mcp-server
```

Replace `ntn_YOUR_TOKEN_HERE` with your Notion integration token.

### Step 3 — Run the setup script

Clone this repo and run:

```bash
git clone https://github.com/YOUR_USERNAME/devlog.git
cd devlog
chmod +x setup.sh
./setup.sh
```

This installs the DevPulse agent globally on your machine by writing to `~/.claude/`.

### Step 4 — Start a new Claude Code session and go

```bash
cd any-project-with-git-commits
claude
```

Then type `/pulse-check`. On first run, DevPulse will auto-create your **DevPulse Profile** and **DevPulse Recaps** databases in Notion.

---

## Notion Databases

DevPulse creates and manages three databases in your Notion workspace:

| Database | Created by | Purpose |
|---|---|---|
| Master Dev Log | You (Step 1) | One row per coding session |
| DevPulse Profile | Auto on first `/pulse-check` | Tracks XP, streak, level, badges |
| DevPulse Recaps | Auto on first `/weekly-recap` | Weekly/monthly summary pages |

---

## How Others Can Use This

DevPulse is designed to be **cloned and run by anyone** with Claude Code. The `setup.sh` script handles everything after you configure your Notion token.

**Use cases:**
- Solo developers who want a dev journal that writes itself
- Tracking your learning progress across side projects
- Building accountability — the streak system makes you not want to miss days
- Showing off your work in weekly recaps

**Customizing for your workflow:**
- Edit `~/.claude/CLAUDE.md` to change badge conditions, level titles, or the XP formula
- Edit `~/.claude/commands/pulse-check.md` to add extra Notion properties
- Add a new command file to `~/.claude/commands/` for any new workflow (e.g. `/standup` to auto-generate a standup from your last 24 hours of commits)

---

## Project Structure

```
devlog/
├── README.md                              ← you are here
├── setup.sh                               ← installs DevPulse globally
├── claude-config/
│   ├── CLAUDE.md                          ← DevPulse agent identity
│   └── commands/
│       ├── pulse-check.md                 ← /pulse-check workflow
│       ├── weekly-recap.md                ← /weekly-recap workflow
│       └── monthly-recap.md               ← /monthly-recap workflow
└── docs/superpowers/
    ├── specs/2026-03-18-devpulse-design.md
    └── plans/2026-03-18-devpulse.md
```

---

## Built With

- [Claude Code CLI](https://claude.ai/code) — the AI agent runtime
- [Notion MCP](https://developers.notion.com/docs/mcp) — reads and writes all Notion data
- [notionhq/notion-mcp-server](https://github.com/makenotion/notion-mcp-server) — MCP server implementation
- Git — the source of truth for what you built

---

## License

MIT
