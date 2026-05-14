---
name: adhd-weekly-wins
description: Friday digest of the week — completed tasks, focus time, mood snapshot. Celebratory and factual, never evaluative.
version: 1.0.0
author: adhd-hermes
metadata:
  hermes:
    tags: [adhd, weekly, review, cron, optional]
    category: productivity
---

# Weekly Wins (optional)

## Purpose

Help ADHD brains register what actually happened this week — because the default experience is
feeling like nothing got done, even when a lot did. Surfaces completed tasks, focus sessions,
and mood (if mood-log is active). Warm and factual, not cheerleading.

"Wins" doesn't mean the week was great. It means: here's what existed.

## Data Sources (all local, no network needed)

- `~/tasks.md` — lines marked `- [x]` this week
- `~/focus-log.md` — completed sessions from focus-session skill
- `~/mood-log.md` — mood entries (if mood-log is active)
- `~/daily-log.md` — evening reflections from daily-review skill

## Summary Format

```
📋 Week of Jan 13–17

✅ Tasks completed: 8
  • Reply to Sarah
  • Write report intro
  • Pay electricity bill
  • + 5 more

⏱ Focus sessions: 4  (total: 1h 45m)

💭 Mood: rough start (Mon–Tue 😤😔), picked up (Wed–Fri 😊⚡😊)

📝 From your notes:
  > "finally got into a flow on Thursday"

That's a real week. See you next week. 👋
```

**Format rules:**
- Show up to 4 completed task names, then `+ N more` for the rest
- Focus row: count + total duration
- Mood row: only if mood-log active and ≥3 entries this week
- One quote from daily-log reflections — the most honest or positive one, verbatim
- Closing line rotates through (never motivational):
  - "That's a real week. See you next week. 👋"
  - "Week done. Rest up. 👋"
  - "Good work this week. 👋"
  - "That happened. See you Monday. 👋"

## What NOT to Include

- No productivity scores, ratings, or percentages
- No comparison to previous weeks
- No pending/incomplete tasks
- No suggestions for next week
- No streaks or consistency metrics

## Cron Setup

Schedule: `0 15 * * 5` (3:00 PM Fridays)

## ADHD Rules

- **Registration over evaluation**: the goal is making the week visible, not graded.
- **Low weeks get the same treatment**: one completed task gets the same warm, matter-of-fact
  tone as twelve. No "it's okay, next week will be better."
- **Reflections humanise the data**: one verbatim quote from the daily log makes it feel real.
- **Nothing about what didn't happen**: no pending tasks, no missed sessions, no skipped check-ins.

## Slash Commands

| Command | Action |
|---|---|
| `/weekly-wins` | Trigger summary now |
| `/weekly-wins setup` | Configure and schedule |
| `/weekly-wins preview` | Preview without delivering |

## Pitfalls

- No completed tasks this week → skip that section, no comment.
- No focus sessions → skip focus row.
- Triggered on Friday morning before day ends → note coverage is Mon–Thu, full summary sends tonight.

## Verification

- [ ] Reads from local files only (works fully offline)
- [ ] 0 completed tasks → section omitted silently
- [ ] Closing line rotates, never motivational
- [ ] No pending tasks appear in the summary
