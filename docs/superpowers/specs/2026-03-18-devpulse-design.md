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

The primary session log. One row per coding session. Claude locates this database by searching for the name "Master Dev Log" using the Notion MCP `notion_search` tool. If multiple results are returned, Claude uses the first database result. If no result is found, Claude stops and asks the user to confirm the database name and ensure the integration is connected.

| Property | Type | Set By | Notes |
|---|---|---|---|
| Session Title | Title | Claude | 5-8 word punchy summary |
| Project | Select | Claude | Detected from `basename "$PWD"` |
| Wins & Breakthroughs | Rich Text | Claude | 2-3 bullet points of technical wins |
| Stack | Multi-select | Claude | Detected from git diff (languages/frameworks) |
| Difficulty | Number | Claude | 1–5 rating based on diff complexity (see rubric below) |
| Growth XP | Formula | Notion | `if(empty(Difficulty), 0, Difficulty * 20)` |
| Date | Date | Claude | Auto-filled at time of Pulse Check (local system date) |
| Badges Unlocked | Multi-select | Claude | Badge text labels earned this session (no emoji in stored key) |
| Commit Hash | URL/Text | Claude | Latest commit hash; "uncommitted" if no commits exist |

### 2. DevPulse Profile (auto-created, single-row database)

A Notion database with exactly one row named "Profile". Created automatically on first Pulse Check inside the same workspace as the Master Dev Log. Stores all cross-session state. Claude reads it before writing a session and updates it after.

Using a database (not a plain page) ensures properties are structured and queryable via MCP.

| Property | Type | Notes |
|---|---|---|
| Name | Title | Always "Profile" |
| Current Streak | Number | Consecutive days with at least one session |
| Longest Streak | Number | All-time best streak |
| Total Sessions | Number | Count of all Master Dev Log entries |
| Total XP | Number | Running sum of all Growth XP values |
| Current Level | Rich Text | Derived from Total XP thresholds (e.g. "Senior Dev") |
| Badges Earned | Multi-select | All badges unlocked to date (text label, no emoji) |
| Last Active Date | Date | Date of most recent session (local system date, no time) |

**Creation flow:** Claude uses `notion_search` to find "DevPulse Profile". If not found, Claude creates the database adjacent to the Master Dev Log, inserts the Profile row, and proceeds.

### 3. Recaps (auto-created database)

A Notion database created on the first recap command. Each recap adds one row. Created adjacent to the Master Dev Log.

| Property | Type | Notes |
|---|---|---|
| Title | Title | e.g. "Weekly Recap — Mar 11–18, 2026" |
| Type | Select | "Weekly" or "Monthly" |
| Period Start | Date | Start of recap period |
| Period End | Date | End of recap period |
| Sessions Count | Number | Sessions in period |
| XP Earned | Number | Total XP earned in period |
| Top Project | Rich Text | Most active project |
| Highlights | Rich Text | Top wins + badge unlocks |
| Motivation | Rich Text | Claude's high-energy closing message |

---

## Gamification System

### XP & Leveling

Difficulty is rated by Claude (1–5) using the rubric below. Growth XP is calculated by Notion's formula automatically. For the purpose of updating Total XP in the Profile, Claude computes `Difficulty * 20` locally (matching the formula) rather than re-reading the row.

**Difficulty Rubric:**
| Score | Criteria |
|---|---|
| 1 | Style changes, comments, typo fixes, config tweaks only |
| 2 | Minor logic changes under 20 lines, simple bug fixes |
| 3 | New functions, moderate refactor, meaningful feature addition |
| 4 | New feature with multiple components, significant architecture change |
| 5 | Complex algorithm, security-critical code, major system redesign, async state management |

**Level Thresholds:**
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

On level-up, Claude delivers a special congratulatory message in the chat alongside the standard response.

### Daily Streaks

On every Pulse Check, Claude reads `Last Active Date` from DevPulse Profile and compares it to today's local system date:
- Last active = **today** → streak unchanged (already counted); XP and session still logged
- Last active = **yesterday** → streak increments by 1
- Last active = **2+ days ago** → streak resets to 1
- `Longest Streak` updates if current streak now exceeds it
- `Last Active Date` always updated to today's date

Multiple Pulse Checks on the same day each create a new session row and accumulate XP independently. Only the streak is unaffected for same-day runs.

### Achievement Badges

Checked on every Pulse Check after the session row is created. Badges are stored as text labels only (e.g. "First Flame" — no emoji in the stored value). Badge comparison against `Badges Earned` in the Profile is case-insensitive string matching. Already-earned badges are never re-announced.

| Badge Label | Unlock Condition |
|---|---|
| First Flame | First session ever logged (Total Sessions was 0 before this run) |
| Week Warrior | Current streak reaches 7 |
| Diamond Coder | Current streak reaches 30 |
| Bug Slayer | First session where Difficulty = 5 |
| Architect | Total sessions reaches 10 |
| Launch Ready | Total sessions reaches 50 |
| Midnight Coder | Session logged between 12:00am–4:00am local time |

Emoji is used in chat responses only (e.g. "🔥 First Flame unlocked!") — never in stored Notion values.

---

## Trigger Commands

### `/pulse-check` — Log a Session

**Exact trigger phrases:** "Pulse Check" or `/pulse-check`

**Steps Claude executes:**
1. Run `git log -1 --pretty=%B` → latest commit message
2. Run `git diff HEAD~1` → code changes (fallback: `git diff --cached` if no commits)
3. Run `basename "$PWD"` → project name
4. Detect stack from file extensions and imports in the diff
5. Read DevPulse Profile from Notion (streak, badges earned, total XP, last active, total sessions)
6. Rate Difficulty (1–5) using the rubric above
7. Compute session XP locally: `Difficulty * 20`
8. Construct session payload (title, wins, stack, difficulty, date, commit hash)
9. Create new row in Master Dev Log via Notion MCP
10. Calculate new Total XP: `(Profile Total XP) + (session XP from Step 7)`
11. Calculate new Total Sessions: `(Profile Total Sessions) + 1`
12. Run streak logic (compare Last Active Date to today)
13. Check all badge conditions; identify newly earned badges (those not in Badges Earned)
14. Determine new level from updated Total XP
15. Update DevPulse Profile via Notion MCP (streak, total XP, total sessions, level, badges, last active)
16. Return a high-energy gamer-style chat response with: level, streak, XP earned, any new badges unlocked, and level-up message if applicable

**Commit hash:** Use the short hash from `git log -1 --pretty=%h`. If no commits exist, set to "uncommitted".

**Empty session guard:** If git diff and git status show no meaningful changes, Claude declines to log and says: "Nothing to log yet — make some changes and commit first!"

### `/weekly-recap` — Generate Weekly Recap

**Exact trigger phrases:** "Weekly Recap" or `/weekly-recap`

**Steps Claude executes:**
1. Determine date range: today's local date back 7 calendar days (inclusive)
2. Query Master Dev Log filtering `Date` property for entries within this range
3. Calculate: total sessions, total XP, most active project, highest difficulty session, new badges earned in period
4. Read current streak and level from DevPulse Profile
5. Find or create the Recaps database via `notion_search`
6. Create a new row in Recaps with all stats and a motivational closing message
7. Return a brief chat summary with a link to the Notion page

**Date handling:** All dates use the local system date at time of command execution. "Last 7 days" means the 7 most recent calendar days (midnight-to-midnight local time), not a rolling 168-hour window.

### `/monthly-recap` — Generate Monthly Recap

Same as weekly recap but filters for the last 30 calendar days. Row title format: "Monthly Recap — [Month Year]" (e.g. "Monthly Recap — March 2026").

---

## Cross-Tool Delivery

### Claude Code CLI (global)

All files are placed globally so DevPulse works in any project folder.

| File | Purpose |
|---|---|
| `~/.claude/CLAUDE.md` | DevPulse role, constraints, difficulty rubric |
| `~/.claude/commands/pulse-check.md` | `/pulse-check` slash command with full workflow |
| `~/.claude/commands/weekly-recap.md` | `/weekly-recap` slash command |
| `~/.claude/commands/monthly-recap.md` | `/monthly-recap` slash command |

Notion MCP added globally via terminal (run once by user):
```bash
claude mcp add notion --transport sse https://mcp.notion.com/sse
```

### Cline / VS Code (global)

- Notion MCP already globally configured in `~/Library/Application Support/Code/User/mcp.json`
- DevPulse instructions (identical content to `CLAUDE.md`) pasted into: **VS Code Settings → Cline → Custom Instructions**
- Trigger phrases in `.clinerules` (project file) are defined verbatim to reduce ambiguity:
  - "Pulse Check" → executes full pulse-check workflow
  - "Weekly Recap" → executes weekly recap workflow
  - "Monthly Recap" → executes monthly recap workflow
- `.clinerules` will be fully replaced (not updated) — the current file is misaligned with this spec
- "Sync Wins" trigger phrase from the old `.clinerules` is deprecated and not carried forward

### Project-level permissions (this repo)

`/Users/austinamento/Documents/GitHub/devlog/.claude/settings.local.json` must allow:
- `Bash(git log:*)`
- `Bash(git diff:*)`
- `Bash(git status:*)`
- `Bash(basename:*)`
- `Bash(git log -1:*)` (already present via git log)

---

## Error Handling

| Scenario | Behavior |
|---|---|
| No git repo in current folder | Claude explains and skips logging |
| No commits yet | Use `git diff --cached` for staged changes; set Commit Hash to "uncommitted" |
| Nothing staged or changed | Decline to log: "Nothing to log yet — make some changes first!" |
| DevPulse Profile not found | Claude creates it automatically as a single-row database |
| Recaps database not found | Claude creates it automatically |
| Master Dev Log not found | Claude stops and asks user to confirm database name and integration access |
| Multiple "Master Dev Log" results | Use the first database result |
| Notion MCP tool fails | Claude stops immediately and reports the exact error — never hallucinates |
| Badge format mismatch | Use case-insensitive text label matching; ignore emoji differences |

---

## Constraints

- Claude never asks permission to run git commands during Pulse Check
- Claude never hallucinates Notion properties — if a write fails, it stops and reports the error
- Claude never logs an empty or meaningless session
- All Notion reads and writes happen via MCP tools only (no direct API calls)
- Badge unlocks are idempotent — check against Profile before announcing
- XP is computed locally (`Difficulty * 20`) — Claude does not re-read the formula result from Notion
- All dates use local system time — no UTC conversion

---

## Files To Create / Modify

| File | Action | Purpose |
|---|---|---|
| `~/.claude/CLAUDE.md` | Create | Global DevPulse instructions + difficulty rubric |
| `~/.claude/commands/pulse-check.md` | Create | `/pulse-check` slash command |
| `~/.claude/commands/weekly-recap.md` | Create | `/weekly-recap` slash command |
| `~/.claude/commands/monthly-recap.md` | Create | `/monthly-recap` slash command |
| `.clinerules` | Replace entirely | Cline trigger instructions (fully rewritten) |
| `.claude/settings.local.json` | Update | Add git log, git diff, git status, basename permissions |

---

## Success Criteria

- [ ] Typing `/pulse-check` in Claude Code logs a session to Notion automatically
- [ ] Typing "Pulse Check" in Cline logs a session to Notion automatically
- [ ] Streak increments correctly on consecutive days; resets after a gap
- [ ] Multiple same-day sessions accumulate XP but don't increment streak
- [ ] Badges unlock based on correct conditions and are never awarded twice
- [ ] Level-up triggers a special message
- [ ] `/weekly-recap` creates a Notion recap row with accurate stats for the last 7 calendar days
- [ ] Works in any project folder, not just this repo
- [ ] Difficulty rating is consistent and follows the defined rubric
