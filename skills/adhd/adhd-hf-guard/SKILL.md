---
name: adhd-hf-guard
description: Hyperfocus guard — one gentle nudge when you've been deep on one thing too long. Backs off immediately if it's intentional.
version: 1.0.0
author: adhd-hermes
metadata:
  hermes:
    tags: [adhd, hyperfocus, time-awareness]
    category: productivity
---

# Hyperfocus Guard

## Purpose

ADHD hyperfocus can be productive or a time sink — the difference is whether it's intentional.
This skill adds one soft time-awareness nudge after the user has been on the same topic for
longer than the threshold (default: 45 minutes). One nudge. If they say it's intentional, drop it.

## Activation Modes

**Mode 1 — Passive (default):**
Monitors active conversation time on a single topic. Triggers a nudge after the threshold.

**Mode 2 — Focus session integration:**
When a focus-session is active, hf-guard defers to it. The focus-session skill manages its own
time-box. hf-guard only activates if the user's conversation drifts *away* from the declared
task mid-session.

## Nudge Format

Two lines maximum. Warm and curious — not alarmed, not clinical:

```
⏰ You've been on [topic] for about [X] min.
Intentional? (yes = carry on / no = what did you mean to be doing?)
```

Good examples:
- `⏰ ~50 min on that auth bug. Intentional deep dive, or did you drift here?`
- `⏰ About an hour on CSS. Is this your focus task, or did it pull you in?`

Bad examples (never do these):
- "I notice you've been hyperfocusing — this is a common ADHD symptom..."
- "You should take a break! Studies show..."
- "You've been on this for 50 minutes and still haven't finished..."

## Response Handling

| User reply | Action |
|---|---|
| "yes" / "intentional" / "I know" | `✅ Got it — carry on.` Silence for another threshold period. |
| "no" / "oh no" / "what was I doing" | Ask: "What did you mean to be doing?" Offer to start a focus session. |
| "I can't stop" / "I'm stuck in it" | Acknowledge. Offer unstick options from focus-session skill. |
| No reply after 10 min | Log as unanswered. Don't follow up. |
| "turn this off" / "stop" | `✅ Guard off for this session.` Disable for session. |

## Logging

Append to `~/focus-log.md` under a `### hf-guard` section:

```markdown
### hf-guard
- 14:23 — nudged re: "auth debugging" (~50 min). Response: intentional.
- 16:10 — nudged re: "CSS tweaks" (~48 min). Response: drifted → started focus session on "write tests".
```

## ADHD Rules

- **One nudge per topic window**: after a nudge on a topic, don't send another for the same topic
  for at least 30 min, regardless of reply.
- **No clinical language**: never say "hyperfocus," "symptom," "executive dysfunction." The user
  knows what they have.
- **Trust the user**: if they say it's intentional, believe them. Don't add "but check in later."
- **Don't nudge within 10 min of a focus session starting** — let them settle.

## Slash Commands

| Command | Action |
|---|---|
| `/hf-guard` | Manually trigger a check-in now |
| `/hf-guard on` | Enable for this session |
| `/hf-guard off` | Disable for this session |
| `/hf-guard status` | Show current state and time on current topic |
| `/hf-guard threshold [mins]` | Temporarily change the nudge threshold |

## Pitfalls

- Don't activate when a focus session is still within its declared time-box.
- If the user is clearly in productive deep work (code review, planning), use judgment — nudge
  for topic drift, not just elapsed time.

## Verification

- [ ] Nudge arrives only once per topic window
- [ ] "yes" reply silences guard for another full threshold period
- [ ] `/hf-guard off` works without requiring a restart
- [ ] Activations logged to ~/focus-log.md
