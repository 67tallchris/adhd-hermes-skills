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

### Research digest sweep
`scripts/adhd-digest.sh` — a standalone weekly research sweep for ADHD / executive-dysfunction content (Reddit, CHADD, ADDitude, PubMed, arXiv). No API keys required; see [Research Digest Sweep](#research-digest-sweep) below.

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

## Research Digest Sweep

`scripts/adhd-digest.sh` gathers candidate items for a weekly ADHD / executive-dysfunction research digest and writes them as markdown (+ a JSON sidecar) for a Hermes scheduled skill to synthesize. Runs unattended via LaunchAgent on an always-on machine. **No API keys required.**

### Sources

| Source | Access |
|---|---|
| Reddit — fresh posts, keyword posts, keyword comments (r/ADHD, r/adhdwomen, r/ADHD_Programmers, r/ExecutiveDysfunction) | [Arctic Shift](https://arctic-shift.photon-reddit.com) archive primary (no login, fresh index) · [pullpush.io](https://pullpush.io) historical fallback · official Reddit script app if credentials are provided |
| CHADD, ADDitude Mag | Free RSS |
| PubMed | E-utilities API, no key |
| arXiv | Atom API |

### Install

```bash
mkdir -p ~/bin
cp scripts/adhd-digest.sh ~/bin/
chmod +x ~/bin/adhd-digest.sh
~/bin/adhd-digest.sh --quick   # supervised test run
```

Optional Reddit script-app credentials (better rate limits + freshest data) in `~/.config/hermes/adhd-digest.env`:

```env
REDDIT_CLIENT_ID=xxxx
REDDIT_CLIENT_SECRET=xxxx
REDDIT_USERNAME=her_reddit_username
REDDIT_PASSWORD=app_password_if_2fa
```

Without credentials the script silently uses the no-login archives — handy because Reddit currently rejects new app creation with "max clients have been reached".

### Usage

```bash
adhd-digest.sh [--quick] [--output DIR]
```

| Env var | Default | Meaning |
|---|---|---|
| `OUTPUT_DIR` | `~/Documents/Hermes Output/ADHD Research/Weekly Digests` | Output root; sweep lands in `sweep/YYYY-MM-DD-sweep.md` (+ `.json`) |
| `WINDOW_DAYS` | `14` | Date window for Reddit items |
| `STALE_WINDOW_DAYS` | `90` | Window for pullpush fallback items (stale index, labeled as historical) |
| `SUBREDDITS` / `QUERIES` | see script | `\|`-separated override lists |

### Scheduling

macOS LaunchAgent (Sunday 8:00, belt-and-suspenders for the Hermes scheduler):

```xml
<!-- ~/Library/LaunchAgents/com.laura.adhd-digest.plist -->
<plist version="1.0">
<dict>
    <key>Label</key><string>com.laura.adhd-digest</string>
    <key>ProgramArguments</key>
    <array><string>/Users/hermes/bin/adhd-digest.sh</string></array>
    <key>StartCalendarInterval</key>
    <dict>
        <key>Weekday</key><integer>0</integer>
        <key>Hour</key><integer>8</integer>
        <key>Minute</key><integer>0</integer>
    </dict>
</dict>
</plist>
```

### Output

The sweep markdown contains per-source sections (fresh posts, keyword posts, comments, feeds, papers), a fetch-health table, snippets and links. The footer spells out the synthesis recipe for the Hermes step: 3–5 key findings, 2–3 new tools/techniques, 1 actionable technique to try, each with source links.

### Notes

- **pullpush.io** works without auth but its index lags ~2 months for these subs → used only as a historical fallback (90-day window, labeled in output).
- **Reddit RSS endpoints are currently dead** (404/redirect to blocks) — not used.
- Mirrors rate-limit: the script backs off on failure and falls back between sources. Partial failures never kill the run — they're reported in the fetch-health table.
- AI ground rules: fetch/summarize only — Reddit's terms prohibit using user content to train models.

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
