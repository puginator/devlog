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
- Total XP earned (sum of Difficulty × 20 for each row)
- Most active project (project name with most rows)
- Highest difficulty session (max Difficulty value and its Session Title)
- Most used stack (most frequent technology across all Stack values)
- New badges earned in period (all unique values from Badges Unlocked across rows)
- Average difficulty across all sessions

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

## Step 7 — Respond
Return a chat summary:
- 📅 Month covered
- 💻 Total sessions + average per week
- ⚡ XP earned this month + all-time total
- 🏆 Current level + progress to next level
- 🔥 Longest streak this month
- 🛠️ Most used stack
- 🏅 Badges earned
- The motivational challenge for next month
