# DevPulse ⚡

> You're building things every day. Wouldn't it be nice to actually see that?

Most developers have no record of their own growth. You ship features, fix bugs, learn new frameworks — and a week later you couldn't tell someone what you built or how much harder it's gotten. DevPulse changes that.

It's a global [Claude Code](https://claude.ai/code) agent that reads your git history after every commit, logs what you built to Notion, and turns your sessions into XP, streaks, badges, and weekly growth narratives — automatically, from any project on your machine.

**Built for the [dev.to Notion MCP Challenge](https://dev.to/challenges/notion-2026-03-04).**

---

## The Problem It Solves

Whether you're learning to code or have been shipping for a decade, the same thing happens: you look back at the week and can't quite articulate what you accomplished. Your git log is a wall of commit hashes. Your brain remembers "I fixed some stuff."

DevPulse gives you:

- **If you're learning** — proof that you're getting better. The difficulty ratings go from 1 (config tweaks) to 5 (complex algorithms). Watch them climb as you grow. Your first week might be all 2s and 3s. Six months later you're cracking 4s and 5s and the XP reflects it. The streak system builds the daily habit that separates developers who improve quickly from those who plateau.

- **If you're experienced** — a searchable record of everything you've built across every project. Weekly recaps that write themselves. A growth narrative every Friday that tells you whether you're shipping bigger things or just grinding. Something to point to during a performance review or portfolio update that isn't "uh, I did a lot of stuff."

---

## What Happens After `/pulse-check`

```
🎮 Async Queue + Video Ad Overlay System

⚡ 80 base × 1.5 (7-day streak) + 10 (daily spark) = 130 XP  |  340 XP total

🏆 LEVEL UP! Junior Dev → Mid Engineer 🎉

🔥 Streak: 7 days

🏅 Badges Unlocked: Week Warrior ⚡

---
- Built async-safe video ad overlay with priority queue — no dropped frames under load
- Added retry logic with exponential backoff for failed ad requests
- Logged to Master Dev Log · Profile updated: 8 sessions, 340 XP, Mid Engineer
```

No manual input. No form to fill out. You committed your code — DevPulse reads the diff and handles the rest.

---

## How It Works

```
You type /pulse-check
        ↓
Claude reads ~/.claude/CLAUDE.md              (DevPulse agent identity + rules)
Claude reads ~/.claude/commands/pulse-check.md (step-by-step workflow)
        ↓
git rev-parse, git log, git diff              (what did you actually build?)
        ↓
Notion MCP → read DevPulse Profile            (your XP, streak, badges, level)
        ↓
Rate difficulty (1–5) → compute XP with multipliers → evaluate quests → check badges
        ↓
Notion MCP → write Master Dev Log row         (permanent session record)
Notion MCP → update DevPulse Profile          (streak, XP, level, badges)
        ↓
🎮 Gamer-style response in terminal
```

No server. No backend. No subscription. The entire state machine — XP, streaks, badges, levels, quests — lives in your Notion workspace. Claude reads it, updates it, and moves on.

---

## Commands

| Command | What it does |
|---|---|
| `/pulse-check` | Log current session → XP, streak, badges, level |
| `/weekly-recap` | Write a Notion recap page for the last 7 days |
| `/monthly-recap` | Write a Notion recap page for the last 30 days |

All commands work in **any project folder** on your machine — no per-repo setup needed.

---

## The Growth Narrative

Every weekly recap generates a **Growth Narrative** written by Claude — a 3–4 sentence analysis of your actual week. Not generic encouragement. Specific observations:

> *"Backend-heavy week — 4 of 5 sessions touched the database layer and your average difficulty climbed to 3.8, up from 2.6 last week. TypeScript was your most-used technology for the third week running. You logged sessions on 5 different days, which is your most consistent week yet. Next week: your streak hits 14 days — push for Streak Legend."*

This is the thing that makes DevPulse different from a plain dev log. It's not just a record — it's a mirror that shows you your own patterns.

---

## Gamification

### XP & Levels

Sessions earn XP based on difficulty, with multipliers for streaks and consecutive hard sessions. The level titles mirror real career progression — intentionally.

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

### XP Multipliers

The formula rewards consistency and pushing yourself:

- **Streak multiplier** — 7+ day streak: 1.5×. 30+ days: 2×.
- **Difficulty run multiplier** — two back-to-back hard sessions (Difficulty ≥ 4): 1.25×.
- **Daily spark** — +10 XP flat on your first session of the day.
- **Quest bonuses** — complete weekly or milestone quests for bonus XP.

### Difficulty Rubric

Claude rates every session against the same rubric — no grade inflation, no sandbagging.

| Score | What it looks like |
|---|---|
| 1 | Style changes, comments, typo fixes, config tweaks |
| 2 | Minor logic changes under 20 lines, simple bug fixes |
| 3 | New functions, moderate refactor, meaningful feature addition |
| 4 | New feature with multiple components, significant architecture change |
| 5 | Complex algorithm, security-critical code, major system redesign |

If you're a learner, watch this number over time. If you're experienced, it's honest signal — most sessions are 3s. The 5s are the ones worth remembering.

### Quests

Weekly quests reset every Monday and give you targets to aim for:

- **Ship It** — 3+ sessions this week
- **Deep Work** — one difficulty-5 session
- **Challenge Accepted** — 2+ sessions at difficulty 4 or above
- **Bug Hunter** — 2+ fix commits this week
- **Polyglot Week** — 3+ different technologies used

Milestone quests never expire — complete them whenever:

- **Century Club** — earn 1,000 total XP
- **Perfectionist** — 3 difficulty-5 sessions
- **Stack Collector** — 5+ distinct technologies across all sessions
- **Explorer** — 3+ distinct projects

### Badges

| Badge | Condition |
|---|---|
| 🔥 First Flame | First session ever |
| ⚡ Week Warrior | 7-day streak |
| 🌟 Streak Legend | 14-day streak |
| 🔩 Iron Will | 21-day streak |
| 💎 Diamond Coder | 30-day streak |
| 🐛 Bug Slayer | First difficulty-5 session |
| 🏗️ Architect | 10 total sessions |
| 🚀 Launch Ready | 50 total sessions |
| 🌙 Midnight Coder | Session logged 12am–4am |
| 🌅 Early Bird | Session logged before 8am |
| 🎯 Dedicated | 25 total sessions |
| 🌊 Deep Diver | 3 difficulty-5 sessions in 7 days |
| 🦋 Comeback Kid | Returned after a 7-day gap |
| ⚡ Double Shift | 2 sessions in one day |
| 🏃 Marathon | 3 sessions in one day |
| 🌐 Polyglot | 5+ technologies in one ISO week |
| 🛠️ Full Stack | Frontend + backend in same session |
| 🎖️ Tech Specialist | Same technology in 10+ sessions |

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
| XP Earned | Number |
| Date | Date |
| Badges Unlocked | Multi-select |
| Commit Hash | URL |
| Commit Message | Rich Text |

Then go to `...` → **Connections** → add your integration to this database.

### Step 2 — Connect Notion MCP to Claude Code

```bash
claude mcp add notion -e OPENAPI_MCP_HEADERS='{"Authorization": "Bearer ntn_YOUR_TOKEN_HERE"}' -- npx -y @notionhq/notion-mcp-server
```

Replace `ntn_YOUR_TOKEN_HERE` with your Notion integration token.

### Step 3 — Run the setup script

Clone this repo and run:

```bash
git clone https://github.com/puginator/devlog.git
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

Then type `/pulse-check`. On first run, DevPulse will auto-create your **DevPulse Profile** and **DevPulse Quests** databases in Notion.

---

## Notion Databases

DevPulse creates and manages four databases in your Notion workspace:

| Database | Created by | Purpose |
|---|---|---|
| Master Dev Log | You (Step 1) | One row per coding session |
| DevPulse Profile | Auto on first `/pulse-check` | XP, streak, level, badges |
| DevPulse Quests | Auto on first `/pulse-check` | Weekly + milestone quests |
| DevPulse Recaps | Auto on first `/weekly-recap` | Weekly/monthly summaries |

---

## Who This Is For

**New to coding?** DevPulse makes the invisible visible. Every session you log is proof of work — proof that you showed up, built something, and got a little better. The streak system is the most important feature for learners: building the habit of shipping daily, even small things, is what separates developers who grow fast from those who don't. And when you can't articulate what you've been working on? Pull up your weekly recap.

**Working professionally?** You already know how fast projects blur together. DevPulse gives you a structured record across every side project and work repo on your machine — searchable by stack, filterable by difficulty, summarized weekly. The growth narrative makes patterns visible that you'd otherwise miss: drift toward lower-complexity sessions, stack ruts, projects you've abandoned. It's also genuinely useful for performance reviews, resume updates, and blog post research.

**Customizing for your workflow:**
- Edit `~/.claude/CLAUDE.md` to change badge conditions, level titles, or the XP formula
- Edit `~/.claude/commands/pulse-check.md` to add extra Notion properties or change the rating rubric
- Add a new command file to `~/.claude/commands/` for any new workflow (e.g. `/standup` to auto-generate a daily standup from your last 24 hours of commits)

---

## Project Structure

```
devlog/
├── README.md                              ← you are here
├── setup.sh                               ← installs DevPulse globally
├── claude-config/
│   ├── CLAUDE.md                          ← DevPulse agent identity + rules
│   └── commands/
│       ├── pulse-check.md                 ← /pulse-check workflow
│       ├── weekly-recap.md                ← /weekly-recap workflow
│       └── monthly-recap.md               ← /monthly-recap workflow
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
