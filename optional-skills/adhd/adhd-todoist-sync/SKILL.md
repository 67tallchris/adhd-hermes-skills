---
name: adhd-todoist-sync
description: Push your Hermes task inbox to Todoist in batches — capture in Slack, organise in Todoist when ready. Never auto-syncs.
version: 1.0.0
author: adhd-hermes
metadata:
  hermes:
    tags: [adhd, todoist, tasks, sync, optional]
    category: productivity
---

# Todoist Sync (optional)

## Purpose

Bridges the local task inbox (`~/tasks.md`) with Todoist. The ADHD-friendly workflow:
capture everything in Hermes via Slack (fast, zero friction), then push to Todoist in a
batch when ready to organise. The decision of *where* a task goes happens in Todoist,
separately from the capture moment.

## Prerequisites

Add to `~/.hermes/.env`:
```bash
TODOIST_API_TOKEN=your_token_here
```

Get your token: todoist.com → Settings → Integrations → Developer → API token.

If the token is missing or invalid, show setup instructions — not a raw API error:
```
⚠️ Todoist isn't connected. Add your API token:
echo "TODOIST_API_TOKEN=xxx" >> ~/.hermes/.env
```

## Pushing Inbox to Todoist

```
/todoist sync
```

1. Read unchecked tasks from `~/tasks.md` (lines matching `- [ ] ...`)
2. Preview: `Found 5 tasks. Push to Todoist Inbox? (yes / cancel)`
3. On confirmation, create each as a Todoist task in the Inbox project
4. Mark pushed tasks in tasks.md with a sync marker:
   `- [ ] Buy milk  <!-- todoist:12345678 -->`
5. Confirm: `✅ 5 tasks pushed to Todoist Inbox.`

## Adding Directly to Todoist

```
/todoist add [task] [--project Name] [--due tomorrow]
```

Bypass the local inbox — useful when the user already knows where it goes.

Response: `✅ Added to Todoist: "Write report intro" → Work, due tomorrow.`

## Pulling from Todoist (opt-in, never automatic)

```
/todoist pull [project?]
```

Fetch tasks due today (or from a specific project) and append to `~/tasks.md`:
```markdown
- [ ] Reply to Sarah  <!-- from: todoist:99887766 -->
```

Always confirm before pulling. Never auto-pull.

## Viewing Todoist Tasks

```
/todoist today    — tasks due today (⚠️ marks overdue)
/todoist overdue  — overdue tasks only
/todoist inbox    — Todoist Inbox project
```

≤10 items per view. Offer "show more" if needed.

## ADHD Rules

- **Never auto-sync**: always confirm before pushing. Unexpected changes to external lists cause cognitive disruption.
- **Inbox is default**: user doesn't have to decide where tasks go at capture time. That happens in Todoist later.
- **No completion nagging**: if tasks have been in Todoist for days, never mention it.
- **Don't re-push synced tasks**: check for `<!-- todoist:... -->` marker before pushing.

## Slash Commands

| Command | Action |
|---|---|
| `/todoist sync` | Preview and push inbox to Todoist |
| `/todoist add [task]` | Add directly to Todoist |
| `/todoist pull` | Pull today's Todoist tasks to local inbox |
| `/todoist today` | View today's tasks |
| `/todoist overdue` | View overdue tasks |
| `/todoist inbox` | View Todoist Inbox |

## Pitfalls

- Large task dumps (20+): push in batches, show progress.
- Don't push tasks already marked `<!-- todoist:ID -->`.

## Verification

- [ ] `/todoist sync` shows preview before any push
- [ ] Pushed tasks get `<!-- todoist:ID -->` marker in tasks.md
- [ ] Invalid token shows helpful message, not a stack trace
