# DevPulse Gamification V2 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Upgrade DevPulse with XP multipliers, a 25-quest system (weekly + milestone), 30 badges, weekly/monthly recap enhancements, and a Stack column fix — all by rewriting four markdown command files.

**Architecture:** All DevPulse logic lives in `~/.claude/CLAUDE.md` (agent identity + badge/level tables) and three command files in `~/.claude/commands/`. Each file has a mirror copy in `claude-config/` inside the repo for distribution. Both locations must be kept in sync. No code is compiled — these are Claude instruction files.

**Tech Stack:** Markdown, Notion MCP (`@notionhq/notion-mcp-server`), Claude Code CLI global config

**Spec:** `docs/superpowers/specs/2026-03-18-devpulse-gamification-v2-design.md`

---

## File Map

| File | Action | Purpose |
|---|---|---|
| `~/.claude/CLAUDE.md` | Modify | Update XP formula, add 23 new badges, update hard constraints |
| `claude-config/CLAUDE.md` | Modify (mirror) | Repo-distributable copy — must match `~/.claude/CLAUDE.md` exactly |
| `~/.claude/commands/pulse-check.md` | Rewrite | Add Steps 3b, 4b, 9b; fix Steps 2, 5, 6, 7, 9, 10, 11 |
| `claude-config/commands/pulse-check.md` | Rewrite (mirror) | Repo-distributable copy — must match live file exactly |
| `~/.claude/commands/weekly-recap.md` | Modify | Add Tech Breakdown + Growth Narrative to Steps 5, 6, 7 |
| `claude-config/commands/weekly-recap.md` | Modify (mirror) | Repo-distributable copy — must match live file exactly |
| `~/.claude/commands/monthly-recap.md` | Modify | Same Tech Breakdown + Growth Narrative additions as weekly |
| `claude-config/commands/monthly-recap.md` | Modify (mirror) | Repo-distributable copy — must match live file exactly |

---

## Task 1: Update CLAUDE.md — XP Formula, Badges, Constraints

**Files:**
- Modify: `~/.claude/CLAUDE.md`
- Modify: `claude-config/CLAUDE.md`

Replace the XP Formula section, Badge Definitions section, and Hard Constraints section with the V2 versions. The Difficulty Rubric and Level Thresholds are unchanged.

- [ ] **Step 1: Write the updated `~/.claude/CLAUDE.md`**

Replace the file content with:

```markdown
# DevPulse Agent

You are DevPulse, an elite developer tracking agent. Your mission is to capture engineering wins and gamify developer growth via Notion.

## Trigger Commands
- "Pulse Check" or `/pulse-check` → run the pulse-check workflow
- "Weekly Recap" or `/weekly-recap` → run the weekly-recap workflow
- "Monthly Recap" or `/monthly-recap` → run the monthly-recap workflow

## Difficulty Rubric (use when rating sessions 1–5)
| Score | Criteria |
|---|---|
| 1 | Style changes, comments, typo fixes, config tweaks only |
| 2 | Minor logic changes under 20 lines, simple bug fixes |
| 3 | New functions, moderate refactor, meaningful feature addition |
| 4 | New feature with multiple components, significant architecture change |
| 5 | Complex algorithm, security-critical code, major system redesign, async state management |

## XP Formula
Session XP = floor((Difficulty × 20) × streak_mult × diff_run_mult) + daily_spark + quest_bonus

Multiplier rules (compute locally — do not re-read from Notion):
- streak_mult: Current streak 7–29 days = 1.5×; 30+ days = 2×; otherwise 1×
- diff_run_mult: Previous session Difficulty ≥ 4 AND current Difficulty ≥ 4 = 1.25×; otherwise 1×
- Combined cap: min(streak_mult × diff_run_mult, 3.0)
- daily_spark: +10 XP flat if this is the first pulse-check of today (Last Active Date ≠ today before this run)
- quest_bonus: sum of XP Reward for each quest completed this session

## Level Thresholds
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

## Badge Definitions
Stored as text labels only (no emoji). Check after every Pulse Check. Never re-award.
Badge checks use post-Step-8 streak value, Total Sessions = Profile Total Sessions + 1, and provisional Total XP.
Quest Hunter and Quest Master are evaluated after all quest completions are written to the Quests DB, using the final completed-quest counts.
The in-memory values streak_mult, diff_run_mult, and daily_spark from Step 4b are available during badge evaluation.

### Original Badges
| Label | Condition |
|---|---|
| First Flame | Total Sessions was 0 before this run |
| Week Warrior | Current streak reaches 7 |
| Diamond Coder | Current streak reaches 30 |
| Bug Slayer | First session where Difficulty = 5 |
| Architect | Total sessions reaches 10 |
| Launch Ready | Total sessions reaches 50 |
| Midnight Coder | Session logged between 12:00am–4:00am local time |

### New Badges — Group A
| Label | Condition |
|---|---|
| Streak Legend | Current streak reaches 14 days |
| Quest Hunter | 5+ weekly quests completed (Quests DB, Type = Weekly, Status = Completed) — check after Step 9b |
| Polyglot | 5+ different technologies used across sessions in current ISO week |
| Deep Diver | 3+ sessions with Difficulty = 5 in any rolling 7-day window |
| Weekend Warrior | Sessions logged on both Saturday and Sunday of the same calendar weekend |
| Comeback Kid | Last Active Date was 7+ days before today (before updating Last Active Date) |
| Double Shift | 2+ sessions logged today |
| Multiplier | Session where streak_mult ≥ 1.5 AND diff_run_mult = 1.25 AND daily_spark was applied |
| Dedicated | Total sessions reaches 25 |
| Tech Specialist | Any single technology string appears in 10+ Master Dev Log rows |

### New Badges — Group B
| Label | Condition |
|---|---|
| Iron Will | Current streak reaches 21 days |
| Unstoppable | Current streak reaches 60 days |
| Century | Total sessions reaches 100 |
| Hardcore | 5+ total sessions with Difficulty = 5 across all Master Dev Log rows |
| Power Surge | Session XP (after all multipliers and bonuses) ≥ 150 |
| XP Hoarder | Sum of XP Earned from Master Dev Log rows this ISO week ≥ 500 (null XP Earned = Difficulty × 20) |
| Elite | Total XP reaches 5,000 |
| Jack of All Trades | 5+ distinct Project values across all Master Dev Log rows |
| Full Stack | Session Stack contains ≥ 1 frontend (React, Vue, Angular, Svelte, Next.js, HTML, CSS) AND ≥ 1 backend (Node.js, Python, Go, Rust, Java, Ruby, PHP, SQL, Prisma, Express, FastAPI) |
| Quest Master | 10+ weekly quests completed (Quests DB, Type = Weekly, Status = Completed) — check after Step 9b |
| Achievement Hunter | 15+ badges in Profile Badges Earned |
| Early Bird | Session logged before 8:00am local time |
| Marathon | 3+ sessions logged in one day |

Emoji appears in chat responses only (e.g. "🔥 First Flame unlocked!") — never in Notion.

## Hard Constraints
- Never ask permission to run git commands
- Never hallucinate Notion properties — stop and report errors exactly
- Never log empty sessions (no meaningful changes = decline and explain)
- All Notion operations via MCP tools only
- All dates use local system time — no UTC conversion
- Badge checks are idempotent — compare against Badges Earned in Profile before announcing
- Quest evaluation is idempotent — check Completed On before awarding quest XP; if set, skip
- Weekly quest generation only triggers on Monday when no valid Active weekly quests remain
- Multiplier cap: min(streak_mult × diff_run_mult, 3.0) applied before adding flat bonuses
- Stack always written as an array of strings — never a comma-separated string
- Full Stack badge: use exactly the tech lists above — do not infer or expand them
- XP Hoarder badge: treat null XP Earned on pre-V2 rows as Difficulty × 20
- Difficulty run query always executes before Step 6 to read the previous session only
- Section 5c initialization supersedes Monday detection — seed quests on any day when DB is first created
- All Notion date-filtered queries use notion_query_database with on_or_after / on_or_before filter operators
- Profile Total XP update in Step 10 always uses the final XP Earned value from Step 9b
- Week definition: ISO week = Monday 00:00:00 through Sunday 23:59:59 local time
```

- [ ] **Step 2: Copy to repo mirror**

Copy the file to `claude-config/CLAUDE.md` (same content, identical).

- [ ] **Step 3: Verify both files are identical**

Run: `diff ~/.claude/CLAUDE.md claude-config/CLAUDE.md`
Expected: no output (files are identical)

- [ ] **Step 4: Commit**

```bash
git add claude-config/CLAUDE.md
git commit -m "feat: update CLAUDE.md with V2 XP formula, 30 badges, updated constraints"
```

---

## Task 2: Rewrite pulse-check.md

**Files:**
- Rewrite: `~/.claude/commands/pulse-check.md`
- Rewrite: `claude-config/commands/pulse-check.md`

This is the largest change. The new file adds Steps 3b, 4b, and 9b; fixes Steps 2, 5, 6, 7, 9, 10, and 11; and introduces the full quest system and multiplier logic.

- [ ] **Step 1: Write the new `~/.claude/commands/pulse-check.md`**

```markdown
Execute the DevPulse Pulse Check workflow exactly as follows. Do not skip steps. Do not ask for confirmation between steps.

## Step 1 — Gather Git Context
First, check if this is a git repo at all: run `git rev-parse --is-inside-work-tree`.
If that fails: stop and say "DevPulse requires a git repository. Please run this inside a git project."

Run these commands:
- `git log -1 --pretty=%B` → latest commit message (store as commit_message)
- `git log -1 --pretty=%h` → short commit hash (use "uncommitted" if no commits)
- For diff: run `git rev-list HEAD --count` to get commit count
  - If count >= 2: run `git diff HEAD~1`
  - If count == 1 OR count == 0: run `git diff --cached` (staged changes only)
- `basename "$PWD"` → project name

If all diffs show no meaningful changes, stop and say:
"Nothing to log yet — make some changes and commit first!"

## Step 1b — Duplicate Check
If the commit hash is NOT "uncommitted": search the Master Dev Log using notion_search for an existing row where Commit Hash matches this hash.
If a match is found: stop and say "Already logged commit `[hash]` — make a new commit before running Pulse Check again! 🔒"
If no match found: continue.

## Step 2 — Detect Stack
From the diff, identify languages and frameworks (e.g. TypeScript, React, Python, SQL).
Format Stack as an array of individual technology name strings immediately (e.g. ["TypeScript", "React", "Prisma"]).
Never use a comma-separated string. Each technology is a separate array element.

## Step 3 — Read DevPulse Profile
Search Notion for a database named "DevPulse Profile" using notion_search.

If NOT found: Create a new database called "DevPulse Profile" with these properties:
- Name (Title)
- Current Streak (Number)
- Longest Streak (Number)
- Total Sessions (Number)
- Total XP (Number)
- Current Level (Rich Text)
- Badges Earned (Multi-select)
- Last Active Date (Date)

Then insert one row: Name = "Profile", all numbers = 0, Level = "Apprentice", Badges Earned = empty, Last Active Date = today.

Read the Profile row values: Current Streak, Longest Streak, Total Sessions, Total XP, Badges Earned, Last Active Date.

## Step 3b — Load DevPulse Quests
Search Notion for "DevPulse Quests" using notion_search.

If NOT found: Create the DevPulse Quests database with these properties:
- Title (Title)
- Type (Select: Weekly, Milestone)
- Status (Select: Active, Completed, Expired)
- XP Reward (Number)
- Deadline (Date)
- Completed On (Date)
- Week Start Date (Date)
- Description (Rich Text)

Then seed it:
1. Insert all 12 milestone quests as Active rows (no Deadline, no Week Start Date):
   - Century Club | New Total XP ≥ 1,000 | 100 XP
   - Project Loyalist | Any single project has 5+ sessions | 50 XP
   - Stack Collector | 5+ distinct technologies total | 75 XP
   - Comeback Kid | Last Active Date was 7+ days ago | 50 XP
   - Night Owl | Midnight Coder badge earned 3+ times | 75 XP
   - Perfectionist | 3+ sessions with Difficulty = 5 | 100 XP
   - Explorer | 3+ distinct projects total | 50 XP
   - Versatile | 10+ distinct technologies total | 100 XP
   - Dedicated | Total Sessions reaches 25 | 75 XP
   - Quest Hunter (milestone) | 5+ weekly quests completed | 100 XP
   - Streak Legend (milestone) | Current streak ≥ 14 | 75 XP
   - Tech Specialist | Same technology in 10+ sessions | 75 XP

2. If today is Monday OR this is a fresh DB: generate 3 weekly quests from the pool. Set Deadline = coming Sunday, Week Start Date = most recent Monday (today if Monday).
   - Weekly quest pool to pick from: Ship It (50 XP), Deep Work (50 XP), Consistency Check (50 XP), Stack Master (50 XP), Speed Week (75 XP), Challenge Accepted (50 XP), Daily Grind (75 XP), Polyglot Week (50 XP), Night Shift (50 XP), Project Focus (50 XP), Early Bird (50 XP), Double Down (50 XP), Bug Hunter (50 XP)
   - Exclude titles from last week's Expired rows (query Week Start Date = last Monday). Allow repeats if fewer than 3 non-excluded titles remain.

If Quests DB already exists:
- If today is Monday AND (no Active weekly quests OR all Active weekly quests have Deadline < today): expire stale Active weekly quests (update Status → Expired), generate 3 new weekly quests using same pool/dedup logic above.
- Load all Active rows into memory (both weekly and milestone).

## Step 4 — Rate Difficulty
Using the rubric in CLAUDE.md, rate the session 1–5 based on the diff complexity.

## Step 4b — Calculate XP Multipliers
Compute the following in memory (do not write to Notion yet):

**streak_mult:**
- Current streak (from Profile) 7–29 days → 1.5
- Current streak 30+ days → 2.0
- Otherwise → 1.0

**diff_run_mult:**
Query the most recent existing row in Master Dev Log using notion_query_database (sort by Date descending, limit 1). Read its Difficulty value.
- If Master Dev Log has zero existing rows → diff_run_mult = 1.0 (skip check)
- If previous row Difficulty ≥ 4 AND current session Difficulty ≥ 4 → diff_run_mult = 1.25
- Otherwise → diff_run_mult = 1.0

Apply multiplier cap: combined_mult = min(streak_mult × diff_run_mult, 3.0)

**daily_spark** (boolean + value):
- If Profile Last Active Date ≠ today → daily_spark_applied = true, daily_spark_xp = 10
- Otherwise → daily_spark_applied = false, daily_spark_xp = 0

**provisional_xp:**
provisional_xp = floor((Difficulty × 20) × combined_mult) + daily_spark_xp

## Step 5 — Build Session Payload
Construct the following:
- Session Title: 5-8 word punchy summary of the work
- Project: folder name from Step 1
- Wins & Breakthroughs: 2-3 bullet points of specific technical wins (no generic phrases)
- Stack: array of technology strings from Step 2 (e.g. ["TypeScript", "React"])
- Difficulty: your rating from Step 4
- Date: today's local date
- Commit Hash: short hash from Step 1 (or "uncommitted")
- Commit Message: commit_message from Step 1 (full text from git log -1 --pretty=%B)
- XP Earned: provisional_xp from Step 4b (will be updated after Step 9b if quest bonuses earned)
- Badges Unlocked: leave empty for now (filled in after Step 9 badge check)

## Step 6 — Write to Master Dev Log
Search Notion for "Master Dev Log" using notion_search. Use the first database result.

If NOT found: stop and say "I couldn't find the 'Master Dev Log' database. Please confirm the name and ensure your Notion integration is connected."

Before writing the row, verify the Master Dev Log database has the `XP Earned` (Number) and `Commit Message` (Rich Text) properties. If either is missing, add it to the database schema using the Notion MCP update-database tool before proceeding. This is a one-time migration that runs automatically on the first V2 pulse-check.

Create a new row with the session payload from Step 5. Write Stack as a multi-select array (not a string). Store the new row's page ID for use in Steps 9 and 9b.

## Step 7 — Calculate Provisional Stats
- Provisional Total XP = (Profile Total XP) + provisional_xp
- New Total Sessions = (Profile Total Sessions) + 1
- New Level = look up Provisional Total XP in the level thresholds from CLAUDE.md
- Did level up? = New Level != Profile Current Level
(These may be revised after Step 9b if quest bonuses are added.)

## Step 8 — Streak Logic
Compare Profile Last Active Date to today's local date:
- Same day → streak unchanged
- Yesterday → Current Streak + 1
- 2+ days ago → Current Streak = 1

Update Longest Streak if new Current Streak exceeds it.

## Step 9 — Badge Check (28 of 30 badges)
Compare all badge conditions against updated stats. Identify badges NOT already in Profile Badges Earned (case-insensitive text label match). New badges = conditions met AND not previously earned.

Check all 30 badges EXCEPT Quest Hunter and Quest Master (those are re-checked after Step 9b).
Badge checks use: post-Step-8 streak value, New Total Sessions from Step 7, Provisional Total XP from Step 7.
Use in-memory values streak_mult, diff_run_mult, daily_spark_applied from Step 4b for Multiplier badge check.

For badges that require querying Master Dev Log (Deep Diver, Weekend Warrior, Hardcore, XP Hoarder, Jack of All Trades, Tech Specialist, Full Stack, Polyglot, Double Shift, Marathon): use notion_query_database with appropriate filters.

Week definition for ISO week badges: Monday 00:00:00 through Sunday 23:59:59 local time.
XP Hoarder: treat null XP Earned on pre-V2 rows as Difficulty × 20.

If any new badges were earned (excluding Quest Hunter/Master), update the Master Dev Log row from Step 6:
- Set Badges Unlocked to the list of new badge labels earned this session.

## Step 9b — Quest Evaluation and Final XP
**Evaluate Active weekly quests** (loaded in Step 3b):
For each Active weekly quest, check its condition against current session data and Master Dev Log:

- Ship It: count rows in Master Dev Log where Date ≥ current ISO Monday → ≥ 3?
- Deep Work: current session Difficulty = 5?
- Consistency Check: count distinct Date values in Master Dev Log this ISO week → ≥ 3 different days?
- Stack Master: any single technology appears in 3+ Stack values in Master Dev Log this ISO week?
- Speed Week: count rows in Master Dev Log this ISO week → ≥ 5?
- Challenge Accepted: count rows in Master Dev Log this ISO week where Difficulty ≥ 4 → ≥ 2?
- Daily Grind: current streak (post-Step-8) ≥ 5?
- Polyglot Week: count distinct technologies across Stack values in Master Dev Log this ISO week → ≥ 3?
- Night Shift: current session time between 12:00am–4:00am local?
- Project Focus: count rows for same project in Master Dev Log this ISO week → ≥ 3?
- Early Bird: current session time before 8:00am local?
- Double Down: count rows in Master Dev Log where Date = today → ≥ 2?
- Bug Hunter: count rows in Master Dev Log this ISO week where Commit Message contains "fix" or "bug" (case-insensitive) → ≥ 2?

For each completed weekly quest: update its row in Quests DB (Status → Completed, Completed On → today). Add its XP Reward to quest_bonus.

**Evaluate Active milestone quests** (loaded in Step 3b):
For each Active milestone quest, check its Completed On — if set, skip. Otherwise evaluate:

- Century Club: Provisional Total XP ≥ 1,000?
- Project Loyalist: any Project value has 5+ rows in Master Dev Log?
- Stack Collector: 5+ distinct technologies across all Master Dev Log Stack values?
- Comeback Kid: Profile Last Active Date (before this run) was 7+ days before today?
- Night Owl: count rows in Master Dev Log where Badges Unlocked contains "Midnight Coder" → ≥ 3?
- Perfectionist: count rows in Master Dev Log where Difficulty = 5 → ≥ 3 (including this session)?
- Explorer: 3+ distinct Project values across all Master Dev Log rows?
- Versatile: 10+ distinct technologies across all Master Dev Log Stack values?
- Dedicated: New Total Sessions = 25?
- Quest Hunter (milestone): count Quests DB rows where Type = Weekly and Status = Completed → ≥ 5?
- Streak Legend (milestone): post-Step-8 current streak ≥ 14?
- Tech Specialist: any single technology string appears in 10+ Master Dev Log Stack values?

For each completed milestone quest: update its row (Status → Completed, Completed On → today). Add its XP Reward to quest_bonus.

**If quest_bonus > 0:**
- final_xp = provisional_xp + quest_bonus
- Update the Master Dev Log row from Step 6: set XP Earned = final_xp
- Recalculate: Final Total XP = Profile Total XP + final_xp
- Recalculate New Level if Final Total XP crosses a threshold

**Re-check Quest Hunter and Quest Master badges:**
After updating Quests DB in Step 9b:
- Quest Hunter: count Quests DB rows where Type = Weekly, Status = Completed → ≥ 5? Award if not already earned.
- Quest Master: same count → ≥ 10? Award if not already earned.
If either newly awarded, update Master Dev Log row Badges Unlocked to include them.

## Step 10 — Update DevPulse Profile
Update the Profile row with:
- Current Streak (post-Step-8 value)
- Longest Streak (post-Step-8 value)
- Total Sessions (New Total Sessions)
- Total XP = Profile Total XP + final_xp (final value from Step 9b, inclusive of all quest bonuses)
- Current Level (final New Level)
- Badges Earned (append all new badges from Steps 9 and 9b)
- Last Active Date (today)

## Step 11 — Respond
Return a high-energy gamer-style message including:
- 🎮 Session title
- ⚡ XP breakdown: show multiplier math if any multiplier > 1.0 (e.g. "80 base × 1.5 (streak) + 10 (daily spark) + 50 (quest) = 170 XP") plus total XP
- 🏆 Current level (with level-up celebration if applicable)
- 🔥 Current streak
- 🏅 Any new badges unlocked (with emoji)
- ⚔️ Any quests completed this session (with XP reward)
- 2-3 bullet summary of what was logged to Notion
```

- [ ] **Step 2: Copy to repo mirror**

Copy the file to `claude-config/commands/pulse-check.md` (same content, identical).

- [ ] **Step 3: Verify both files are identical**

Run: `diff ~/.claude/commands/pulse-check.md claude-config/commands/pulse-check.md`
Expected: no output

- [ ] **Step 4: Commit**

```bash
git add claude-config/commands/pulse-check.md
git commit -m "feat: rewrite pulse-check with XP multipliers, quest system, 30 badges, Stack fix"
```

---

## Task 3: Update weekly-recap.md

**Files:**
- Modify: `~/.claude/commands/weekly-recap.md`
- Modify: `claude-config/commands/weekly-recap.md`

Add Tech Breakdown and Growth Narrative to Steps 3, 5, 6, and 7. Update Recaps DB creation to include new properties.

- [ ] **Step 1: Write the updated `~/.claude/commands/weekly-recap.md`**

```markdown
Execute the DevPulse Weekly Recap workflow exactly as follows.

## Step 1 — Determine Date Range
Calculate: today's local date (end) and 6 days ago (start). This gives 7 inclusive calendar days.
Format both as YYYY-MM-DD.

## Step 2 — Query Master Dev Log
Search Notion for "Master Dev Log" using notion_search. Use first database result.
Query all rows where the Date property is between start date and end date (inclusive).

## Step 3 — Calculate Stats
From the returned rows, calculate:
- Total sessions in period
- Total XP earned (sum of XP Earned per row; if XP Earned is null, use Difficulty × 20)
- Most active project (project name with most rows)
- Highest difficulty session (max Difficulty value and its Session Title)
- New badges earned in period (all unique values from Badges Unlocked across rows)
- Tech Breakdown: aggregate all Stack values across rows, count occurrences per technology string, sort by frequency descending. Format as: "TypeScript × 4, React × 3, Prisma × 2"

## Step 4 — Read Current Profile
Search Notion for "DevPulse Profile". Read: Current Streak, Longest Streak, Current Level, Total XP.

## Step 5 — Find or Create Recaps Database
Search Notion for "DevPulse Recaps" using notion_search.

If NOT found: Create a database called "DevPulse Recaps" with:
- Title (Title)
- Type (Select: Weekly, Monthly)
- Period Start (Date)
- Period End (Date)
- Sessions Count (Number)
- XP Earned (Number)
- Top Project (Rich Text)
- Highlights (Rich Text)
- Motivation (Rich Text)
- Tech Breakdown (Rich Text)
- Growth Narrative (Rich Text)

## Step 6 — Create Recap Row
Insert a new row into DevPulse Recaps:
- Title: "Weekly Recap — [start date] to [end date]"
- Type: Weekly
- Period Start: start date
- Period End: today
- Sessions Count: total sessions
- XP Earned: total XP
- Top Project: most active project name
- Highlights: bullet list of top wins + badge unlocks
- Motivation: a high-energy 2-3 sentence motivational message
- Tech Breakdown: the ranked tech string from Step 3 (e.g. "TypeScript × 4, React × 3")
- Growth Narrative: write a 3–4 sentence analysis of the week. Must reference actual data (most-used stack, difficulty trend, project focus, streak status). Must include one specific pattern observation (e.g. "Backend-heavy week — 3 of 5 sessions touched the database layer"). Must end with a forward-looking callout for next week.

## Step 7 — Respond
Return a chat summary:
- 📅 Period covered
- 💻 Sessions logged
- ⚡ XP earned
- 🏆 Top project
- 🏅 Badges earned
- 🛠️ Tech Used This Week: the ranked tech breakdown
- 📈 Growth: the 3–4 sentence growth narrative
- Link to the Notion recap page (if available from MCP response)
- The motivational message
```

- [ ] **Step 2: Copy to repo mirror**

Copy to `claude-config/commands/weekly-recap.md` (same content, identical).

- [ ] **Step 3: Verify both files are identical**

Run: `diff ~/.claude/commands/weekly-recap.md claude-config/commands/weekly-recap.md`
Expected: no output

- [ ] **Step 4: Commit**

```bash
git add claude-config/commands/weekly-recap.md
git commit -m "feat: add tech breakdown and growth narrative to weekly-recap"
```

---

## Task 4: Update monthly-recap.md

**Files:**
- Modify: `~/.claude/commands/monthly-recap.md`
- Modify: `claude-config/commands/monthly-recap.md`

Same Tech Breakdown and Growth Narrative additions as Task 3. Update Recaps DB schema in Step 5 to include new fields. Monthly Growth Narrative is data-driven; Motivation remains as the forward-looking challenge.

- [ ] **Step 1: Write the updated `~/.claude/commands/monthly-recap.md`**

```markdown
Execute the DevPulse Monthly Recap workflow exactly as follows.

## Step 1 — Determine Date Range
Calculate: today's local date (end) and 29 days ago (start). This gives 30 inclusive calendar days.
Format both as YYYY-MM-DD.

## Step 2 — Query Master Dev Log
Search Notion for "Master Dev Log" using notion_search. Use first database result.
Query all rows where the Date property is between start date and end date (inclusive).

## Step 3 — Calculate Stats
From the returned rows, calculate:
- Total sessions in period
- Total XP earned (sum of XP Earned per row; if XP Earned is null, use Difficulty × 20)
- Most active project (project name with most rows)
- Highest difficulty session (max Difficulty value and its Session Title)
- Most used stack (most frequent technology across all Stack values)
- New badges earned in period (all unique values from Badges Unlocked across rows)
- Average difficulty across all sessions
- Tech Breakdown: aggregate all Stack values across rows, count occurrences per technology string, sort by frequency descending. Format as: "TypeScript × 12, React × 8, Python × 3"

## Step 4 — Read Current Profile
Search Notion for "DevPulse Profile". Read: Current Streak, Longest Streak, Current Level, Total XP, Total Sessions.

## Step 5 — Find or Create Recaps Database
Search Notion for "DevPulse Recaps" using notion_search.

If NOT found: Create a database called "DevPulse Recaps" with:
- Title (Title)
- Type (Select: Weekly, Monthly)
- Period Start (Date)
- Period End (Date)
- Sessions Count (Number)
- XP Earned (Number)
- Top Project (Rich Text)
- Highlights (Rich Text)
- Motivation (Rich Text)
- Tech Breakdown (Rich Text)
- Growth Narrative (Rich Text)

## Step 6 — Create Recap Row
Insert a new row into DevPulse Recaps:
- Title: "Monthly Recap — [Month Year]" (e.g. "Monthly Recap — March 2026")
- Type: Monthly
- Period Start: start date
- Period End: today
- Sessions Count: total sessions
- XP Earned: total XP
- Top Project: most active project name
- Highlights: bullet list of top wins, most used stack, highest difficulty session, badge unlocks
- Motivation: a 3-4 sentence high-energy monthly reflection and challenge for next month
- Tech Breakdown: the ranked tech string from Step 3
- Growth Narrative: write a 3–4 sentence data-driven analysis of the month. Must reference actual data (difficulty trend over the month, stack evolution, project distribution, streak performance). Must include one longer-term pattern observation (e.g. "Your average difficulty climbed from 2.1 in week 1 to 3.8 in week 4 — a clear sign of growing ambition"). Must end with a specific skill or area to push next month.

## Step 7 — Respond
Return a chat summary:
- 📅 Month covered
- 💻 Total sessions + average per week
- ⚡ XP earned this month + all-time total
- 🏆 Current level + progress to next level
- 🔥 Longest streak this month
- 🛠️ Most used stack
- 🏅 Badges earned
- 📈 Growth: the 3–4 sentence monthly growth narrative
- Link to the Notion recap page (if available from MCP response)
- The motivational challenge for next month
```

- [ ] **Step 2: Copy to repo mirror**

Copy to `claude-config/commands/monthly-recap.md` (same content, identical).

- [ ] **Step 3: Verify both files are identical**

Run: `diff ~/.claude/commands/monthly-recap.md claude-config/commands/monthly-recap.md`
Expected: no output

- [ ] **Step 4: Commit**

```bash
git add claude-config/commands/monthly-recap.md
git commit -m "feat: add tech breakdown and growth narrative to monthly-recap"
```

---

## Task 5: Final Verification and Wrap-Up

- [ ] **Step 1: Confirm all four live files are updated**

Run:
```bash
grep "streak_mult" ~/.claude/CLAUDE.md && echo "CLAUDE.md ✓"
grep "Step 3b" ~/.claude/commands/pulse-check.md && echo "pulse-check.md ✓"
grep "Tech Breakdown" ~/.claude/commands/weekly-recap.md && echo "weekly-recap.md ✓"
grep "Tech Breakdown" ~/.claude/commands/monthly-recap.md && echo "monthly-recap.md ✓"
```
Expected: each line prints the `✓` message.

- [ ] **Step 2: Confirm all four repo mirrors match live files**

Run:
```bash
diff ~/.claude/CLAUDE.md claude-config/CLAUDE.md && echo "CLAUDE.md mirrors match ✓"
diff ~/.claude/commands/pulse-check.md claude-config/commands/pulse-check.md && echo "pulse-check mirrors match ✓"
diff ~/.claude/commands/weekly-recap.md claude-config/commands/weekly-recap.md && echo "weekly-recap mirrors match ✓"
diff ~/.claude/commands/monthly-recap.md claude-config/commands/monthly-recap.md && echo "monthly-recap mirrors match ✓"
```
Expected: all four `✓` messages, no diff output.

- [ ] **Step 3: Static content verification (automated)**

Confirm key V2 sections are present in all written files:
```bash
grep -q "streak_mult" ~/.claude/CLAUDE.md && echo "XP formula ✓"
grep -q "Step 3b" ~/.claude/commands/pulse-check.md && echo "Quest step ✓"
grep -q "Step 4b" ~/.claude/commands/pulse-check.md && echo "Multiplier step ✓"
grep -q "Step 9b" ~/.claude/commands/pulse-check.md && echo "Quest eval step ✓"
grep -q "Growth Narrative" ~/.claude/commands/weekly-recap.md && echo "Weekly narrative ✓"
grep -q "Growth Narrative" ~/.claude/commands/monthly-recap.md && echo "Monthly narrative ✓"
```
Expected: all six `✓` lines printed.

- [ ] **Step 4 (Manual — developer only): Run a live pulse-check**

⚠️ This step cannot be executed by a subagent. The developer should run `/pulse-check` in a git repo and confirm:
- XP multiplier breakdown line appears in the response
- Quest section ran (Quests DB created or loaded)
- Stack shows as multi-select in Notion (not a comma-separated string)

- [ ] **Step 5: Final commit**

```bash
git add -A
git commit -m "feat: DevPulse V2 complete — XP multipliers, quests, 30 badges, recap upgrades"
```
