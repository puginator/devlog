# DevPulse — Design Spec
**Date:** 2026-03-18
**Project:** devlog
**Hackathon:** dev.to Notion MCP Challenge (deadline: 2026-03-29)

---

## Overview

DevPulse is a cross-tool AI agent that monitors a developer's local environment, analyzes code changes via git, and automatically logs engineering wins to Notion using the Notion MCP. It gamifies the developer experience with daily streaks, achievement badges, XP-based leveling, and auto-generated weekly/monthly recap pages — all powered by Claude (Claude Code CLI + Cline in VS Code).

---

## Goals

- Log coding sessions to Notion with zero friction (one command)
- Track developer growth over time via XP, levels, streaks, and badges
- Work across Claude Code CLI and Cline (VS Code) without duplication
- Auto-generate weekly and monthly recap pages in Notion
- Qualify for the dev.to Notion MCP Challenge via technical depth and originality

---

## Notion Structure

### 1. Master Dev Log (existing database)

The primary session log. One row per coding session.

| Property | Type | Set By | Notes |
|---|---|---|---|
| Session Title | Title | Claude | 5-8 word punchy summary |
| Project | Select | Claude | Detected from `basename "$PWD"` |
| Wins & Breakthroughs | Rich Text | Claude | 2-3 bullet points of technical wins |
| Stack | Multi-select | Claude | Detected from git diff (languages/frameworks) |
| Difficulty | Number | Claude | 1–5 rating based on diff complexity |
| Growth XP | Formula | Notion | `if(empty(Difficulty), 0, Difficulty * 20)` |
| Date | Date | Claude | Auto-filled at time of Pulse Check |
| Badges Unlocked | Multi-select | Claude | Any badges earned this session |
| Commit Hash | URL/Text | Claude | Latest commit hash or link |

### 2. DevPulse Profile (auto-created page)

A single Notion page created on first Pulse Check. Claude reads and updates it every session. Stores cross-session state.

| Field | Type | Notes |
|---|---|---|
| Current Streak | Number | Consecutive days with at least one session |
| Longest Streak | Number | All-time best streak |
| Total Sessions | Number | Count of all Master Dev Log entries |
| Total XP | Number | Sum of all Growth XP values |
| Current Level | Text | Derived from Total XP thresholds |
| Badges Earned | Multi-select | All badges unlocked to date |
| Last Active Date | Date | Date of most recent session |

### 3. Recaps (auto-created folder)

Created on first recap command. Each recap is a new Notion page inside this folder.

---

## Gamification System

### XP & Leveling

Difficulty is set by Claude (1–5) based on git diff complexity. Growth XP is calculated automatically by Notion's formula. Total XP is accumulated in the DevPulse Profile.

| Level | Title | Total XP Required |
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

On level-up, Claude delivers a special congratulatory message in the chat.

### Daily Streaks

On every Pulse Check, Claude reads `Last Active Date` from DevPulse Profile:
- If last active was **today** → no change (session already counted)
- If last active was **yesterday** → streak increments by 1
- If last active was **2+ days ago** → streak resets to 1
- `Longest Streak` is updated if current streak exceeds it
- `Last Active Date` is always updated to today

### Achievement Badges

Badges are checked on every Pulse Check and unlocked once. New badges are written to both the session row (`Badges Unlocked`) and the Profile page (`Badges Earned`).

| Badge | Condition |
|---|---|
| 🔥 First Flame | First session ever logged |
| ⚡ Week Warrior | Current streak reaches 7 days |
| 💎 Diamond Coder | Current streak reaches 30 days |
| 🐛 Bug Slayer | First session with Difficulty = 5 |
| 🏗️ Architect | Total sessions reaches 10 |
| 🚀 Launch Ready | Total sessions reaches 50 |
| 🌙 Midnight Coder | Session logged between 12:00am–4:00am |

---

## Trigger Commands

### `/pulse-check` — Log a Session

**Steps Claude executes:**
1. Run `git log -1 --pretty=%B` → latest commit message
2. Run `git diff HEAD~1` → code changes
3. Run `basename "$PWD"` → project name
4. Detect stack from file extensions and imports in the diff
5. Read DevPulse Profile from Notion (streak, badges, total XP, last active)
6. Rate Difficulty (1–5) based on diff complexity
7. Construct session payload (title, wins, stack, difficulty, date, commit)
8. Create new row in Master Dev Log via Notion MCP
9. Calculate new Total XP (previous total + this session's Growth XP)
10. Update streak logic, check all badge conditions
11. Update DevPulse Profile via Notion MCP (streak, XP, level, badges, last active)
12. Return a high-energy gamer-style response with level, streak, and any new badges

**If no commits exist:** Claude checks staged or recent file changes instead. If nothing meaningful is found, it declines to log and explains why.

### `/weekly-recap` — Generate Weekly Recap Page

**Steps Claude executes:**
1. Query Master Dev Log for entries where Date is within the last 7 days
2. Calculate: total sessions, total XP earned, most active project, highest difficulty session, new badges earned
3. Read current streak and level from DevPulse Profile
4. Create a new Notion page inside the Recaps folder titled `Weekly Recap — [Date Range]`
5. Populate with: stat summary, top wins, badge highlights, motivational message
6. Return a brief chat summary with a link to the Notion page

### `/monthly-recap` — Generate Monthly Recap Page

Same as weekly recap but filters for the last 30 days. Page title: `Monthly Recap — [Month Year]`.

---

## Cross-Tool Delivery

### Claude Code CLI (global)
- `~/.claude/CLAUDE.md` — DevPulse instructions loaded in every session
- `~/.claude/commands/pulse-check.md` — `/pulse-check` slash command
- `~/.claude/commands/weekly-recap.md` — `/weekly-recap` slash command
- `~/.claude/commands/monthly-recap.md` — `/monthly-recap` slash command
- Notion MCP added globally via: `claude mcp add notion --transport sse https://mcp.notion.com/sse`

### Cline / VS Code (global)
- DevPulse instructions pasted into Cline's **Custom Instructions** field (VS Code Settings → Cline → Custom Instructions)
- Notion MCP already configured globally in `~/Library/Application Support/Code/User/mcp.json`
- Triggered by typing "Pulse Check", "Weekly Recap", or "Monthly Recap" in the Cline chat

---

## Error Handling

| Scenario | Behavior |
|---|---|
| No git repo in current folder | Claude explains and skips logging |
| No commits yet | Claude checks staged/unstaged changes instead |
| DevPulse Profile not found | Claude creates it automatically |
| Recaps folder not found | Claude creates it automatically |
| Notion MCP tool fails | Claude stops, reports exact error, does not hallucinate |
| Empty session (no meaningful changes) | Claude declines to log, asks user to make changes first |

---

## Constraints

- Claude never asks permission to run git commands during Pulse Check
- Claude never hallucinates Notion properties — if a property doesn't exist, it reports the error
- Claude never logs an empty session
- All Notion writes happen via MCP tools only (no direct API calls)
- Badge unlocks are idempotent — already-earned badges are never re-announced

---

## Files To Create

| File | Purpose |
|---|---|
| `~/.claude/CLAUDE.md` | Global DevPulse instructions for Claude Code |
| `~/.claude/commands/pulse-check.md` | `/pulse-check` slash command |
| `~/.claude/commands/weekly-recap.md` | `/weekly-recap` slash command |
| `~/.claude/commands/monthly-recap.md` | `/monthly-recap` slash command |
| `.clinerules` (update existing) | DevPulse instructions for Cline (already exists, needs update) |

---

## Success Criteria

- [ ] Typing `/pulse-check` in Claude Code logs a session to Notion automatically
- [ ] Typing "Pulse Check" in Cline logs a session to Notion automatically
- [ ] Streak increments correctly on consecutive days
- [ ] Badges unlock and are never awarded twice
- [ ] Level-up triggers a special message
- [ ] `/weekly-recap` creates a Notion page with accurate stats
- [ ] Works across any project folder, not just this repo
