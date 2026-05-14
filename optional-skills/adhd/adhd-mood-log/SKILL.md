---
name: adhd-mood-log
description: One emoji per day — no journaling pressure. Optional notes. Weekly pattern summary on Fridays.
version: 1.0.0
author: adhd-hermes
metadata:
  hermes:
    tags: [adhd, mood, wellbeing, cron, optional]
    category: productivity
---

# Mood Log (optional)

## Purpose

Lightweight emotional check-in for ADHD self-awareness. One emoji is the whole ask. Optional
note if the user wants to say more. Weekly, the agent surfaces patterns — framed with curiosity,
not analysis.

## Daily Check-in

Delivered at configured time (default: 12:00):

```
💭 Mood check — one emoji is enough:

😊 good  😐 okay  😔 low  😤 frustrated  😴 tired  🌊 overwhelmed  ⚡ buzzing
(or send your own)
```

**Response handling:**

| Reply | Action |
|---|---|
| Single emoji | Log it. Reply: `✅ Logged.` Nothing more. |
| Emoji + text | Log both. Reply: `✅ Logged.` |
| Text description | Convert to nearest emoji + log text as note |
| "skip" / no reply | Log nothing. Never follow up. |

Confirmation is exactly one word after the checkmark. No "Thanks for sharing!", no validation phrases.

## Log Format

`~/mood-log.md` — appended daily:

```markdown
## 2024-01-15 (Monday)
- 12:03 — 😤 — "nothing connecting, kept re-reading the same paragraph"

## 2024-01-16 (Tuesday)
- 12:01 — 😊

## 2024-01-17 (Wednesday)
- [skipped]
```

## Weekly Pattern Summary

Delivered on Fridays at the same time as the daily check-in:

```
📊 This week's mood:

Mon 😤 · Tue 😊 · Wed – · Thu 😐 · Fri ⚡

Mondays were rough. Fridays had more energy.
Notes: "nothing connecting" (Mon), "finally got into a flow" (Thu)

No action needed — just awareness. 💙
```

Rules:
- Facts first, minimal interpretation
- Never suggest "you should try X on Mondays"
- If fewer than 3 days logged, show what exists, no comment on gaps
- "No action needed" line is always there — mood logging is not self-improvement

## ADHD Rules

- **One emoji = complete entry**: never suggest they should write more.
- **Skips are neutral**: logged as `[skipped]`, no comment ever.
- **Don't connect mood to productivity**: never say "you felt bad on days you didn't complete tasks."
- **Emotional range is valid**: frustration and overwhelm are not problems to solve.
- **Weekly summary is descriptive, not prescriptive**.

## Slash Commands

| Command | Action |
|---|---|
| `/mood [emoji] [note?]` | Log a mood entry now |
| `/mood log` | Show this week's mood log |
| `/mood summary` | Trigger weekly summary now |
| `/mood off` | Disable scheduled check-ins |
| `/mood on` | Re-enable scheduled check-ins |

## Pitfalls

- Don't auto-log mood from emotional messages in other conversations — only log explicit `/mood` calls
  or replies to the scheduled prompt.
- Don't infer mood from tone. Only log what's explicitly given.

## Verification

- [ ] Scheduled check-in arrives at configured time
- [ ] Single emoji logs correctly to ~/mood-log.md
- [ ] Skipped days appear as `[skipped]`, not blank
- [ ] Weekly summary contains no prescriptions
