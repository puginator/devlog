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
