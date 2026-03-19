# DevPulse Gamification V2 — Design Spec

**Date:** 2026-03-18
**Status:** Approved
**Scope:** XP multipliers, quest system, expanded badges (30 total), weekly recap upgrade, Stack column fix

---

## 1. Overview

This spec extends the existing DevPulse system with:
- A stacking XP multiplier system rewarding streaks, difficulty runs, and daily activity
- A dual-track quest system (weekly rotating challenges + permanent milestone quests) stored in a new Notion DB
- An expanded badge roster of 30 total achievements
- An upgraded `/weekly-recap` and `/monthly-recap` that surface tech breakdown and a Claude-written growth narrative
- A fix for the Stack multi-select property not being written to Master Dev Log

All changes are implemented as updates to `~/.claude/CLAUDE.md` and the three command files in `~/.claude/commands/`.

---

## 2. Notion Schema Changes

### 2a. New Database: DevPulse Quests

Auto-created on first pulse-check after this update if not found via `notion_search`.

| Property | Type | Notes |
|---|---|---|
| Title | Title | Quest name |
| Type | Select | Weekly, Milestone |
| Status | Select | Active, Completed, Expired |
| XP Reward | Number | Flat XP bonus on completion |
| Deadline | Date | Weekly quests only; set to Sunday of current ISO week |
| Completed On | Date | Set when Status → Completed |
| Week Start Date | Date | Weekly quests only; the Monday this quest was generated. Used for deduplication to avoid repeating quests from prior week. |
| Description | Rich Text | Human-readable quest condition |

### 2b. Updated: Master Dev Log

Add two new properties:
- `XP Earned` (Number) — DevPulse writes the actual post-multiplier XP here. The existing `Growth XP` formula column is left intact but treated as cosmetic-only. For rows written before V2, `XP Earned` will be null; treat null as `Difficulty × 20` (base XP) when summing for badge/quest evaluation.
- `Commit Message` (Rich Text) — The full latest commit message from `git log -1 --pretty=%B`. Required for Bug Hunter quest evaluation.

### 2c. Updated: DevPulse Recaps

Add two new properties:
- `Tech Breakdown` (Rich Text) — ranked list of technologies used this period with session counts
- `Growth Narrative` (Rich Text) — Claude-written 3–4 sentence analysis of the period

---

## 3. Week Definition

> **"Current week" throughout this spec means ISO week: Monday 00:00:00 through Sunday 23:59:59 local time.** All quest conditions and badge conditions that reference "this week" use this definition. This differs from the rolling 7-day window used in `/weekly-recap`; recaps use their own date range and are not affected by this definition.

---

## 4. XP Multiplier System

### Formula

```
Session XP = floor((Difficulty × 20) × streak_mult × diff_run_mult) + daily_spark + quest_bonus
```

Multipliers are capped at 3× combined: `min(streak_mult × diff_run_mult, 3.0)`.

### Multiplier Definitions

| Multiplier | Trigger | Value |
|---|---|---|
| Streak (mid) | Current streak 7–29 days | 1.5× |
| Streak (max) | Current streak 30+ days | 2× |
| Difficulty Run | Previous session Difficulty ≥ 4 AND current session Difficulty ≥ 4 | 1.25× |
| Daily Spark | First pulse-check of today (Last Active Date ≠ today before this run) | +10 XP flat |
| Quest Bonus | Each quest completed this session | Per-quest XP Reward value (not flat +50) |

### Difficulty Run Detection

During Step 4b, before writing any new row, query the most recent existing row in Master Dev Log (sort by Date descending, limit 1) and read its `Difficulty` value.
- If Master Dev Log has zero existing rows: skip difficulty run check, set `diff_run_mult = 1.0`.
- If the previous row's Difficulty ≥ 4 and current session Difficulty ≥ 4: set `diff_run_mult = 1.25`.
- Otherwise: `diff_run_mult = 1.0`.

This query must execute before Step 6 (which writes the current session row) so it returns the previous session only.

### XP Written to Notion

- Step 6: Write `XP Earned = floor((Difficulty × 20) × streak_mult × diff_run_mult) + daily_spark` (quest bonuses not yet evaluated). Write `Commit Message` field with the latest commit message.
- Step 9b: After quest evaluation, if any quest bonuses were earned, update the Master Dev Log row's `XP Earned` to the final value inclusive of all quest bonuses.
- Step 10: Profile Total XP = Profile Total XP + `XP Earned` (the final value from Step 9b).

### Multiplier Reporting

The pulse-check response (Step 11) must show the multiplier breakdown when any multiplier > 1.0 applies:
```
⚡ XP: 80 base × 1.5 (streak) × 1.25 (diff run) + 10 (daily spark) + 50 (quest) = 210 XP
```

---

## 5. Quest System

### 5a. Weekly Challenges

Three quests are active at a time, selected randomly from the pool below each Monday. They expire at end of Sunday (Deadline = Sunday of the current ISO week). On each pulse-check, Claude evaluates all Active weekly quests against current session data and cumulative data from Master Dev Log.

**Weekly Quest Pool (13 quests):**

| Quest | Condition | XP Reward |
|---|---|---|
| Ship It | 3+ sessions logged this ISO week (query Master Dev Log where Date ≥ Monday) | +50 XP |
| Deep Work | Current session Difficulty = 5 | +50 XP |
| Consistency Check | Sessions logged on 3+ different calendar days this ISO week | +50 XP |
| Stack Master | Same technology appears in 3+ session Stack values this ISO week | +50 XP |
| Speed Week | 5+ sessions logged this ISO week | +75 XP |
| Challenge Accepted | 2+ sessions with Difficulty ≥ 4 this ISO week | +50 XP |
| Daily Grind | Current streak ≥ 5 days | +75 XP |
| Polyglot Week | 3+ different technologies used across sessions this ISO week | +50 XP |
| Night Shift | Current session logged between 12:00am–4:00am local time | +50 XP |
| Project Focus | 3+ sessions on same project this ISO week | +50 XP |
| Early Bird | Current session logged before 8:00am local time | +50 XP |
| Double Down | 2+ sessions logged today (Date = today in Master Dev Log) | +50 XP |
| Bug Hunter | 2+ Master Dev Log rows this ISO week where Commit Message contains "fix" or "bug" (case-insensitive) | +50 XP |

**Weekly Quest Lifecycle:**
1. **Monday check:** If today is Monday AND (no Active weekly quests exist OR all Active weekly quests have Deadline < today): expire stale Active quests, generate 3 new weekly quests. When selecting quests, query Quests DB for Expired rows where `Week Start Date` = last Monday — exclude those titles when selecting new quests. If fewer than 3 non-excluded titles remain in the pool, allow repeats to fill remaining slots.
2. **Every pulse-check:** Evaluate all Active weekly quests. For each completed quest, mark Status = Completed, Completed On = today, add its `XP Reward` to `quest_bonus`.
3. **Next Monday:** Remaining Active quests from prior week are expired at step 1.

**Note on Section 4c vs Monday Detection:** The Monday detection rule above only applies when the Quests DB already exists. If the Quests DB is being created for the first time (Section 5c), Section 5c governs initial quest seeding regardless of day of week.

### 5b. Milestone Quests

Permanent quests that unlock once. Checked at every pulse-check. Once Completed On is set, never re-evaluated.

**Milestone Quest Pool (12 quests):**

| Quest | Condition | XP Reward |
|---|---|---|
| Century Club | New Total XP ≥ 1,000 | +100 XP |
| Project Loyalist | Any single Project value has 5+ rows in Master Dev Log | +50 XP |
| Stack Collector | 5+ distinct technology strings across all Master Dev Log Stack values | +75 XP |
| Comeback Kid | Profile Last Active Date was 7+ days before today (evaluated before updating Last Active Date) | +50 XP |
| Night Owl | Midnight Coder badge earned 3+ times (count rows in Master Dev Log where Badges Unlocked contains "Midnight Coder") | +75 XP |
| Perfectionist | 3+ rows in Master Dev Log with Difficulty = 5 (including current session) | +100 XP |
| Explorer | 3+ distinct Project values across all Master Dev Log rows | +50 XP |
| Versatile | 10+ distinct technology strings across all Master Dev Log Stack values | +100 XP |
| Dedicated | New Total Sessions = 25 | +75 XP |
| Quest Hunter | 5+ rows in Quests DB with Type = Weekly and Status = Completed | +100 XP |
| Streak Legend | New Current Streak ≥ 14 | +75 XP |
| Tech Specialist | Any single technology string appears in 10+ Master Dev Log Stack values | +75 XP |

**Milestone Quest Lifecycle:**
- Each pulse-check: for each Active milestone quest, evaluate condition. If met, mark Completed, Completed On = today, add `XP Reward` to `quest_bonus`. If already Completed (Completed On is set), skip.

### 5c. DevPulse Quests DB Initialization (First Run)

If Quests DB not found during pulse-check (via `notion_search`):
1. Create DevPulse Quests DB with the full schema from Section 2a.
2. Seed all 12 milestone quests as Active rows (no Deadline, no Week Start Date).
3. Generate 3 weekly quests from the pool as Active rows. Set Deadline = coming Sunday. Set Week Start Date = the most recent Monday (today if Monday). This initialization runs regardless of the day of the week.

### 5d. Notion MCP Queries for Quest Evaluation

Quest conditions that require filtered queries against Master Dev Log use `notion_query_database` (Notion API `POST /databases/{id}/query` with a filter body). This tool must be available from the installed `@notionhq/notion-mcp-server`. If the tool name differs in the running MCP version, use whatever database-query tool is available. Date-range filters use the `on_or_after` / `on_or_before` filter operators on the `Date` property.

---

## 6. Expanded Badge Roster (30 Total)

Badges stored as text labels only (no emoji) in Profile `Badges Earned` Multi-select. Checked after every pulse-check via full badge list in CLAUDE.md. Never re-awarded (case-insensitive label match against existing earned badges).

### Original 7 Badges (unchanged)

| Label | Condition |
|---|---|
| First Flame | Total Sessions was 0 before this run |
| Week Warrior | Current streak reaches 7 |
| Diamond Coder | Current streak reaches 30 |
| Bug Slayer | First session where Difficulty = 5 |
| Architect | Total sessions reaches 10 |
| Launch Ready | Total sessions reaches 50 |
| Midnight Coder | Session logged between 12:00am–4:00am local time |

### New Badges — Group A (10 badges)

| Label | Condition |
|---|---|
| Streak Legend | Current streak reaches 14 days |
| Quest Hunter | 5+ weekly quests completed (Quests DB, Type = Weekly, Status = Completed) |
| Polyglot | 5+ different technologies used across sessions in current ISO week |
| Deep Diver | 3+ sessions with Difficulty = 5 within any rolling 7-day window (query Master Dev Log: Difficulty = 5 and Date ≥ 7 days ago, count ≥ 3) |
| Weekend Warrior | Sessions logged on both Saturday and Sunday of the same calendar weekend (query Master Dev Log for Date values) |
| Comeback Kid | Last Active Date was 7+ days before today (same condition as Comeback Kid milestone quest) |
| Double Shift | 2+ sessions logged today |
| Multiplier | Session where streak_mult ≥ 1.5 AND diff_run_mult = 1.25 AND daily_spark was applied |
| Dedicated | Total sessions reaches 25 |
| Tech Specialist | Any single technology string appears in 10+ Master Dev Log rows |

### New Badges — Group B (13 badges)

| Label | Condition |
|---|---|
| Iron Will | Current streak reaches 21 days |
| Unstoppable | Current streak reaches 60 days |
| Century | Total sessions reaches 100 |
| Hardcore | 5+ total sessions with Difficulty = 5 across all Master Dev Log rows |
| Power Surge | Session XP (after all multipliers and bonuses) ≥ 150 |
| XP Hoarder | Sum of XP Earned from Master Dev Log rows where Date is in current ISO week ≥ 500 (treat null XP Earned as Difficulty × 20) |
| Elite | Total XP reaches 5,000 |
| Jack of All Trades | 5+ distinct Project values across all Master Dev Log rows |
| Full Stack | Session Stack contains ≥ 1 frontend tech AND ≥ 1 backend tech. Frontend: React, Vue, Angular, Svelte, Next.js, HTML, CSS. Backend: Node.js, Python, Go, Rust, Java, Ruby, PHP, SQL, Prisma, Express, FastAPI |
| Quest Master | 10+ weekly quests completed (Quests DB, Type = Weekly, Status = Completed) |
| Achievement Hunter | 15+ badges in Profile Badges Earned |
| Early Bird | Session logged before 8:00am local time |
| Marathon | 3+ sessions logged in one day |

---

## 7. Weekly Recap Upgrade

### New Recap Sections

**Tech Breakdown** (written to `Tech Breakdown` property in Recaps DB):
- Aggregate all `Stack` values from Master Dev Log rows in the recap period
- Count occurrences per technology string
- Sort by frequency descending
- Format: `TypeScript × 4, React × 3, Prisma × 2`

**Growth Narrative** (written to `Growth Narrative` property in Recaps DB):
- Claude writes a 3–4 sentence analysis of the period
- Must reference actual data: most-used stack, difficulty trend, project focus, streak status
- Must include one specific pattern observation (e.g. "Backend-heavy week — 3 of 5 sessions touched the database layer")
- Must end with a forward-looking callout for next week

### Updated Recap Chat Response (Step 7 in weekly-recap.md)

Add to existing response:
- 🛠️ Tech Used This Week: ranked tech breakdown
- 📈 Growth: the 3–4 sentence narrative

### Monthly Recap

Apply same Tech Breakdown and Growth Narrative additions to `/monthly-recap`. The existing Motivation field is kept. Add Growth Narrative as a separate field covering data-driven patterns; Motivation covers the forward-looking challenge.

---

## 8. Stack Column Fix

### Root Cause

`pulse-check.md` Step 2 detects technologies but Step 6 does not enforce array formatting when passing to the Notion MCP, causing the multi-select write to fail.

### Fix

In `pulse-check.md` Step 5 (Build Session Payload):
> Stack must be formatted as an array of individual technology name strings (e.g. `["TypeScript", "React", "Prisma"]`). Never pass as a comma-separated string. Each technology is a separate array element.

In Step 6, explicitly use the multi-select array format when creating the Master Dev Log row.

---

## 9. Updated pulse-check.md Step Order

| Step | Description |
|---|---|
| Step 1 | (existing) Gather Git Context |
| Step 1b | (existing) Duplicate Check |
| Step 2 | (existing) Detect Stack → format as array immediately |
| Step 3 | (existing) Read DevPulse Profile |
| Step 3b | **NEW** Read/create DevPulse Quests DB. Load Active weekly quests. Load Active milestone quests. If DB not found, run Section 5c initialization. |
| Step 4 | (existing) Rate Difficulty |
| Step 4b | **NEW** Calculate XP multipliers. Query last Master Dev Log row (before Step 6 writes current row) for difficulty run check. Handle zero-row edge case. Compute streak_mult, diff_run_mult, daily_spark. |
| Step 5 | Build Session Payload. XP Earned = floor((Difficulty × 20) × streak_mult × diff_run_mult) + daily_spark. quest_bonus = 0 (provisional). Stack as array. Commit Message = git log output. |
| Step 6 | Write to Master Dev Log with XP Earned (provisional), Stack (array), Commit Message. |
| Step 7 | **Provisional** New Total XP = Profile Total XP + provisional XP Earned. New Level, Did Level Up? (may be revised after Step 9b). |
| Step 8 | (existing) Streak Logic |
| Step 9 | Badge Check — all 30 badges **except Quest Hunter and Quest Master** (those require post-quest-evaluation counts). Badge checks use the streak value from Step 8, Total Sessions = Profile Total Sessions + 1, and provisional Total XP from Step 7. The in-memory values `streak_mult`, `diff_run_mult`, and `daily_spark` (boolean: was +10 XP applied?) from Step 4b remain available for badge evaluation here. |
| Step 9b | **NEW** Evaluate all Active weekly quests. Evaluate all Active milestone quests. Compute total quest_bonus. If quest_bonus > 0: update Master Dev Log row XP Earned += quest_bonus. Recalculate New Total XP = Profile Total XP + final XP Earned. Recalculate New Level. Then re-check Quest Hunter (5+ weekly quests completed) and Quest Master (10+ weekly quests completed) badge conditions using updated Quests DB counts — award if threshold met and not already earned. |
| Step 10 | Update DevPulse Profile. Total XP uses final XP Earned from Step 9b. |
| Step 11 | Response: multiplier breakdown, quest completions, new badges, level-up if applicable. |

---

## 10. Hard Constraints (Additions)

- Quest evaluation is idempotent: always check `Completed On` before awarding quest XP. If set, skip.
- Weekly quest generation only triggers on Monday when no valid Active weekly quests remain.
- Multiplier cap: `min(streak_mult × diff_run_mult, 3.0)` applied before adding flat bonuses.
- Stack detection always produces an array. Never a string.
- Full Stack badge: use exactly the tech lists in Section 6 — do not infer or expand them.
- XP Hoarder badge: treat null `XP Earned` on pre-V2 rows as `Difficulty × 20`.
- Difficulty run query always executes before Step 6 to guarantee it reads the previous session.
- Section 5c initialization supersedes Monday detection — seed quests on any day when DB is first created.
- All Notion date-filtered queries use `notion_query_database` with `on_or_after` / `on_or_before` filter operators.
- Profile Total XP update in Step 10 always uses the final `XP Earned` value from Step 9b, not the provisional value from Step 7.
