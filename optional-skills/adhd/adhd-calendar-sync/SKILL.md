---
name: adhd-calendar-sync
description: Read Google Calendar and create focus blocks — see free time, get meeting warnings during sessions, schedule intentionally.
version: 1.0.0
author: adhd-hermes
metadata:
  hermes:
    tags: [adhd, calendar, google, oauth, optional]
    category: productivity
---

# Calendar Sync (optional)

## Purpose

Connect Hermes to Google Calendar to support ADHD time-awareness:
- Show today's schedule and — crucially — **free time blocks**
- Warn about upcoming meetings during a focus session
- Create focus blocks as protected calendar events
- Find open slots when planning work time

## Prerequisites — OAuth

This skill does nothing without a valid Google OAuth token.

**Setup:**
1. Use the google-workspace skill or set up OAuth manually
2. Token should be accessible via environment or config
3. If token is missing: `⚠️ Google Calendar isn't connected. Set up Google Workspace integration first.`

Never surface a raw API error.

## When to Use

- "What do I have today", "any meetings coming up", "when am I free"
- A focus session is starting — proactively check for nearby meetings
- "Block time for X", "schedule a focus session"
- Morning check-in (if calendar-sync active, daily-review surfaces first meeting)

## Viewing Schedule

Format as a compact list — free blocks prominently included:

```
📅 Today:
• 10:00 — Team standup (30 min)
• 14:00 — 1:1 with manager (1 hr)

Free: 8:30–10:00 · 11:00–14:00 · 15:00–17:30
```

Don't show meeting descriptions, locations, or attendees unless asked.

## Meeting Warning During Focus Sessions

Check for events in the next 15 minutes when a focus session is active:

```
⚠️ Team standup in 12 min.
Wrap up? (yes / extend until after / ignore)
```

## Creating a Focus Block

When user asks to block time:
1. Find next available free slot matching the requested duration
2. Propose: `📅 Free slot: today 11:00–12:00. Create focus block for "Write report"? (yes / different time)`
3. On confirmation, create event titled `🎯 Focus: [task]`, marked Busy

## Integration with daily-review

When both skills are active, morning check-in can include:
```
Today's first commitment: Team standup at 10:00.
You have ~1.5 hrs free before that.
```

## ADHD Rules

- **Show free time prominently**: ADHD brains need to see open space, not just obligations.
- **No calendar anxiety**: if the day is packed, just show the facts — no "busy day!" commentary.
- **Protect focus blocks**: create calendar events as Busy so others see them as occupied.
- **Meeting warnings at 12–15 min**: not 5 minutes before — that's too late to wrap up gracefully.

## Slash Commands

| Command | Action |
|---|---|
| `/calendar today` | Today's schedule + free blocks |
| `/calendar week` | This week's events |
| `/calendar free [duration]` | Find next free slot of X minutes |
| `/calendar block [task] [dur?]` | Create a focus block |
| `/calendar next` | Show the next upcoming event |

## Pitfalls

- Only access primary calendar by default. If the user has multiple calendars, ask which to watch.
- Don't create recurring events unless explicitly asked.
- If OAuth token is expired: show setup instructions, not a raw error.

## Verification

- [ ] `/calendar today` returns events and free blocks
- [ ] Focus block appears in Google Calendar as Busy
- [ ] Expired token shows helpful message, not a stack trace
