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

2. Generate 3 weekly quests (always, regardless of day — this is DB initialization). Set Deadline = coming Sunday, Week Start Date = most recent Monday (today if Monday).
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

Check the 28 badges listed in CLAUDE.md that are NOT Quest Hunter or Quest Master (those two are re-checked after Step 9b).
Badge checks use: post-Step-8 streak value, New Total Sessions from Step 7, Provisional Total XP from Step 7.
Use in-memory values streak_mult, diff_run_mult, daily_spark_applied from Step 4b for Multiplier badge check.

For badges that require querying Master Dev Log (Deep Diver, Weekend Warrior, Hardcore, XP Hoarder, Jack of All Trades, Tech Specialist, Full Stack, Polyglot, Double Shift, Marathon): use notion_query_database with appropriate filters.

Week definition for ISO week badges: Monday 00:00:00 through Sunday 23:59:59 local time.
XP Hoarder: treat null XP Earned on pre-V2 rows as Difficulty × 20.

If any new badges were earned (excluding Quest Hunter/Master), update the Master Dev Log row from Step 6:
- Set Badges Unlocked to the list of new badge labels earned this session.

## Step 9b — Quest Evaluation and Final XP
Set final_xp = provisional_xp as the default (overridden below if quest_bonus > 0).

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
- ⚡ XP breakdown: show multiplier math if any multiplier > 1.0 (e.g. "80 base × 1.5 (streak) × 1.25 (diff run) + 10 (daily spark) + 50 (quest) = 210 XP") plus total XP
- 🏆 Current level (with level-up celebration if applicable)
- 🔥 Current streak
- 🏅 Any new badges unlocked (with emoji)
- ⚔️ Any quests completed this session (with XP reward)
- 2-3 bullet summary of what was logged to Notion
