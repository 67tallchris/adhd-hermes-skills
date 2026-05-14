---
name: adhd-task-capture
description: Low-friction ADHD task inbox — capture anything instantly, sort later. Appends to ~/tasks.md.
version: 1.0.0
author: adhd-hermes
metadata:
  hermes:
    tags: [adhd, tasks, capture, inbox]
    category: productivity
---

# Task Capture

## Purpose

Get the thought out of the user's head and into a file in under 10 seconds. No organisation
required upfront. Sorting happens later — or never. Still better than losing the thought.

## When to Use

Trigger on any of: "remind me", "I need to", "add a task", "capture", "don't let me forget",
"write this down", "brain dump", or a natural mention of a commitment mid-conversation.

Also triggered directly with `/capture [text]`.

Never ask for a category, due date, priority, or project before capturing. Capture first, always.

## Procedure

1. **Extract the task(s)** from what the user said. Multiple items → each becomes its own line.

2. **Format each task:**
   ```
   - [ ] <task text>  <!-- captured: YYYY-MM-DD HH:MM -->
   ```

3. **Append to the tasks file** — never overwrite. If `~/tasks.md` doesn't exist, create it:
   ```markdown
   # Task Inbox

   Tasks land here first. Organise when ready — no pressure.

   ---
   ```

4. **Confirm in one line with a ✅.** Nothing more.
   - Good: `✅ "Buy milk" captured.`
   - Bad: `Great! I've added "Buy milk" to your task list. Is there anything else you'd like to capture today?`

## ADHD Rules

- **Accept fragments verbatim**: "milk", "call doctor thing", "that email from tuesday" are valid. Don't clean them up.
- **Batch silently**: 10 items at once → add all 10, confirm with `✅ 10 tasks captured.`
- **No judgment**: Never comment on the number of tasks or how long something has been uncaptured.
- **Don't split unless obvious**: "buy milk and eggs" → one task unless they're clearly separable.

## Slash Commands

| Command | Action |
|---|---|
| `/capture [text]` | Capture immediately |
| `/inbox` | Show first 20 lines of tasks.md |
| `/inbox all` | Show full tasks.md |

## Verification

- [ ] New task line(s) appended with timestamp
- [ ] Confirmation sent in ≤1 line
- [ ] No advice, questions, or commentary added
