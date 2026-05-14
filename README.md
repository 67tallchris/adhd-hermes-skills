# ADHD Hermes Skills Pack

ADHD-specific skills for [Hermes Agent](https://hermes-agent.nousresearch.com), designed for low-friction, shame-free productivity support.

---

## What's Included

### Core skills — always on
Drop these in `~/.hermes/skills/adhd/`. They load every session.

| Skill | What it does |
|---|---|
| `task-capture` | Instant inbox — capture anything, sort later. Writes to ~/tasks.md |
| `focus-session` | Pomodoro sessions with drift check-ins via cron |
| `daily-review` | Scheduled morning intention + evening wrap-up |
| `hf-guard` | One gentle nudge when you've been deep on something too long |

### Optional skills — enable when ready
Live in `~/.hermes/optional-skills/adhd/`. Activate by symlinking into skills/adhd/.

| Skill | What it does | Needs |
|---|---|---|
| `mood-log` | One emoji/day check-in + Friday pattern summary | Nothing |
| `weekly-wins` | Friday digest of completed tasks + focus time | Nothing |
| `todoist-sync` | Batch-push inbox tasks to Todoist | API token |
| `calendar-sync` | Read/create Google Calendar events | Google OAuth |

### SOUL.md
ADHD-aware persona: short responses, no shame, no productivity lectures, no unsolicited advice.

---

## Quick Install

```bash
# 1. Clone this repo
git clone https://github.com/YOUR_USERNAME/adhd-hermes-skills.git
cd adhd-hermes-skills

# 2. Copy core skills
cp -r skills/adhd/* ~/.hermes/skills/adhd/

# 3. Copy SOUL.md (backs up existing)
[ -f ~/.hermes/SOUL.md ] && cp ~/.hermes/SOUL.md ~/.hermes/SOUL.md.bak
cp SOUL.md ~/.hermes/SOUL.md

# 4. Verify
hermes skills list | grep adhd
```

---

## Log Files

All data stays local in plain markdown:

| File | Contents |
|---|---|
| `~/tasks.md` | Task inbox |
| `~/focus-log.md` | Focus sessions + hf-guard activations |
| `~/daily-log.md` | Morning intentions + evening reflections |
| `~/mood-log.md` | Mood entries |

---

## Usage Examples

```bash
# Capture a task
/capture buy oat milk

# Start a focus session
/focus write report intro 25

# Check your inbox
/inbox

# View today's focus sessions
/sessions
```

---

## License

MIT
