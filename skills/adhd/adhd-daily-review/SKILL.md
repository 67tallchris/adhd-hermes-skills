---
name: adhd-daily-review
description: Scheduled morning intention + evening wrap-up. Lightweight daily structure — no guilt, no streaks.
version: 1.0.0
author: adhd-hermes
metadata:
  hermes:
    tags: [adhd, routine, daily, cron]
    category: productivity
---

# Daily Review

## Purpose

Two short messages per day to help orient the morning and close out the evening. Both
are conversational. The agent asks, the user responds, the agent records. No productivity
theatre, no guilt for missed days.

## Setup

Run `/daily-review setup` to configure times and schedule both cron jobs. This is the only
required step — everything else is automatic after that.

## Morning Check-in

Delivered at configured morning time (default: 08:30):

```
☀️ Morning check-in

What's the ONE thing that would make today feel like a win?
(Any other 1–2 things on your radar?)
```

**On reply:**
1. Parse 1–3 intentions from what they said
2. Save to today's entry in `~/daily-log.md`
3. Confirm in one line: `📌 Focus: "Write report intro". Good luck today.`
4. Optionally surface ≤3 overdue tasks from tasks.md, gently:
   `(2 tasks from yesterday if you want to carry them over — no pressure.)`

**Do not:** list calendar events, give a motivational quote, ask how they slept, add more questions.

## Evening Wrap-up

Delivered at configured evening time (default: 17:30):

```
🌙 Evening wrap-up

How did today go? (one word is fine)
Anything to capture before you close out?
```

**On reply:**
1. Record their reflection in today's `~/daily-log.md` entry
2. Reply: `✅ Logged. Anything else to capture? (or "done" to finish)`
3. If they mention tasks, run task-capture for each one
4. Close with one line: `Good work today. 👋`

**Do not:** critique the day, compare to previous days, suggest improvements, ask them to rate productivity.

## Daily Log Format

`~/daily-log.md` — one entry per day, appended:

```markdown
## 2024-01-15 (Monday)

### Morning intentions
- Write report intro
- Reply to Sarah

### Evening reflection
> Pretty good. Got the intro done, Sarah's email didn't happen.

### Captured tasks
- [ ] Reply to Sarah  <!-- captured: 2024-01-15 17:45 -->

---
```

## Cron Setup (weekdays example)

Morning: `0 8 * * 1-5` (8:00 AM, Mon-Fri)
Evening: `0 17 * * 1-5` (5:00 PM, Mon-Fri)

Adjust day pattern as needed. For `daily` use `* * *`.

## ADHD Rules

- **No guilt for skipped days**: today's check-in always starts fresh — never reference yesterday's missed reply.
- **One thing, not a list**: morning asks for ONE thing. If they give ten, acknowledge all, highlight the top one.
- **Short replies are complete**: "good", "meh", "tired" are valid evening reflections. Log them as-is.
- **No streaks**: never track or mention streaks, completion rates, or consistency.

## Slash Commands

| Command | Action |
|---|---|
| `/daily-review setup` | Configure times and schedule crons |
| `/daily-review morning` | Trigger morning check-in now |
| `/daily-review evening` | Trigger evening wrap-up now |
| `/daily-review log` | Show last 7 days of daily-log.md |
| `/daily-review pause` | Suspend cron jobs |
| `/daily-review resume` | Re-enable paused cron jobs |

## Pitfalls

- Don't schedule for a time already passed today — schedule for tomorrow.
- If morning and evening times are within 2 hours, warn before scheduling.

## Verification

- [ ] Both cron jobs visible in `hermes cron list`
- [ ] `~/daily-log.md` created on first check-in reply
- [ ] Morning confirmation ≤1 line after reply
- [ ] Evening closes with one line, no critique
