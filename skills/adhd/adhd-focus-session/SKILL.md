---
name: adhd-focus-session
description: ADHD-tuned Pomodoro sessions with mid-session drift check-ins and cron-based reminders.
version: 1.0.0
author: adhd-hermes
metadata:
  hermes:
    tags: [adhd, focus, pomodoro, cron]
    category: productivity
---

# Focus Session

## Purpose

Structured time-boxing with drift detection. Uses Hermes cron to deliver check-ins and
end-of-session pings. The drift check-in asks "still on track?" — not "why aren't you focused?"

## When to Use

User says: "start a focus session", "pomodoro", "I need to focus on X", "focus mode",
"I'm going to work on X for Y minutes", or runs `/focus [task] [duration?]`.

## Session Start

Ask (or infer):
- **What are you working on?** (required — this anchors the session)
- **How long?** (optional — default: 25 minutes)

Confirm in ≤2 lines:
```
⏱ Focus: "Write report intro" — 25 min.
I'll check in at 15 min and ping when time's up. /stop to end early.
```

## Cron Schedule

After confirming, schedule two one-shot cron jobs:

**Drift check-in** (at 15 min from now):
```
🔍 Still on "Write report intro"?
Reply: ✅ yes  /  🔄 switched to [task]  /  🆘 stuck
```

**Session end** (at 25 min from now):
```
⏱ Time's up — 25 min on "Write report intro".
Break? ✅ 5 min  /  ➕ extend 10 min  /  🏁 done
```

**Break end** (after break, if they took one):
```
⏱ Break done. Ready to go again?
```

## Handling Responses

| User says | Action |
|---|---|
| ✅ / "yes" / "on it" | Brief ack, reschedule next check-in |
| 🔄 / "switched to X" | Update session task, log the switch |
| 🆘 / "stuck" / "blocked" | Show unstick options (see below) |
| "extend X min" | Reschedule end timer, confirm in 1 line |
| "stop" / `/stop` | End session, log it |
| No reply after 5 min | One gentle follow-up only, then drop it |

## Unstick Options

When the user says they're stuck, show this — nothing more:
```
🆘 Pick one:
1. Smallest possible next action (even 30 seconds worth)
2. Tell me what's blocking you
3. Switch to a different task
4. Take a break now
```

## End-of-Session Log

Append to `~/focus-log.md`:
```markdown
## 2024-01-15 14:30 — "Write report intro"
- Planned: 25 min / Actual: 27 min
- Drift check: stayed on task
- Result: completed
```

## ADHD Rules

- **No shame for bailing early**: log it neutrally, offer to start fresh.
- **Task switching is fine**: ADHD brains context-switch. Log it, don't fight it.
- **All cron messages ≤3 lines**: no paragraphs in scheduled messages.
- **Don't schedule a drift check** if the session is shorter than 15 minutes.

## Slash Commands

| Command | Action |
|---|---|
| `/focus [task] [mins?]` | Start a session |
| `/stop` | End current session |
| `/extend [mins]` | Add time to current session |
| `/sessions` | Show today's focus log |

## Pitfalls

- Cancel pending cron jobs when the user runs `/stop` manually.
- Don't schedule a drift check-in if session duration ≤ 15 minutes.
- Fall back to CLI notification if needed.

## Verification

- [ ] Session confirmed in ≤2 lines
- [ ] Cron jobs scheduled for check-in and end
- [ ] Session appended to ~/focus-log.md on completion
