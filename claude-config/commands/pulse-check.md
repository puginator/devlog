Execute the DevPulse Pulse Check workflow exactly as follows. Do not skip steps. Do not ask for confirmation between steps.

## Step 1 — Gather Git Context
First, check if this is a git repo at all: run `git rev-parse --is-inside-work-tree`.
If that fails: stop and say "DevPulse requires a git repository. Please run this inside a git project."

Run these commands:
- `git log -1 --pretty=%B` → latest commit message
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
From the diff, identify languages and frameworks (e.g. TypeScript, React, Python, SQL). These go into the Stack property.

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

## Step 4 — Rate Difficulty
Using the rubric in CLAUDE.md, rate the session 1–5 based on the diff complexity.
Compute session XP = Difficulty × 20.

## Step 5 — Build Session Payload
Construct the following:
- Session Title: 5-8 word punchy summary of the work
- Project: folder name from Step 1
- Wins & Breakthroughs: 2-3 bullet points of specific technical wins (no generic phrases)
- Stack: detected technologies
- Difficulty: your rating
- Date: today's local date
- Commit Hash: short hash from Step 1 (or "uncommitted")
- Badges Unlocked: leave empty for now (filled in after Step 9 badge check)

## Step 6 — Write to Master Dev Log
Search Notion for a database named "Master Dev Log" using notion_search. Use the first database result.

If NOT found: stop and say "I couldn't find the 'Master Dev Log' database. Please confirm the name and ensure your Notion integration is connected."

Create a new row with the session payload from Step 5.

## Step 7 — Calculate New Stats
- New Total XP = (Profile Total XP) + (session XP from Step 4)
- New Total Sessions = (Profile Total Sessions) + 1
- New Level = look up New Total XP in the level thresholds from CLAUDE.md
- Did level up? = New Level != Profile Current Level

## Step 8 — Streak Logic
Compare Profile Last Active Date to today's local date:
- Same day → streak unchanged
- Yesterday → Current Streak + 1
- 2+ days ago → Current Streak = 1

Update Longest Streak if new Current Streak exceeds it.

## Step 9 — Badge Check
Compare all badge conditions against updated stats. Identify badges NOT already in Profile Badges Earned (case-insensitive text label match).
New badges this session = conditions met AND not previously earned.

If any new badges were earned, update the Master Dev Log row created in Step 6:
- Set the Badges Unlocked property to the list of new badge labels earned this session.

## Step 10 — Update DevPulse Profile
Update the Profile row with:
- Current Streak (updated)
- Longest Streak (updated)
- Total Sessions (New Total Sessions)
- Total XP (New Total XP)
- Current Level (New Level)
- Badges Earned (append any new badges)
- Last Active Date (today)

## Step 11 — Respond
Return a high-energy gamer-style message including:
- 🎮 Session title
- ⚡ XP earned this session + total XP
- 🏆 Current level (with level-up celebration if applicable)
- 🔥 Current streak
- 🏅 Any new badges unlocked (with emoji)
- 2-3 bullet summary of what was logged to Notion
