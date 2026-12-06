#!/usr/bin/env bash
#
# adhd-digest.sh — weekly ADHD research sweep for Hermes
# =====================================================================
# Gathers candidate items for the weekly ADHD/executive-dysfunction
# digest and writes them as markdown (+ a JSON sidecar) for the Hermes
# synthesis step. Runs unattended via LaunchAgent (see Hermes Setup
# Plan §11.2).
#
# Sources swept:
#   • Reddit — fresh posts + keyword posts + keyword comments from the
#     configured subreddits. If Reddit script-app credentials are
#     present in the env file, uses the official OAuth API; otherwise
#     uses the no-login archives: arctic-shift (fresh index) primary,
#     pullpush.io (reliable but ~2 months behind) as historical fallback.
#   • CHADD and ADDitude RSS feeds
#   • PubMed (E-utilities, no key needed)
#   • arXiv (Atom API)
#
# NOT swept here (done outside this script / by Hermes itself):
#   • Google Scholar Alerts — arrive by email; point Hermes at the inbox.
#   • YouTube channel transcripts — needs yt-dlp / a transcript skill.
#
# Usage:
#   adhd-digest.sh [--quick] [--output DIR] [--help]
#
# Environment / config (all optional, defaults shown):
#   ENV_FILE=~/.config/hermes/adhd-digest.env
#       If it exists, sourced for Reddit credentials:
#         REDDIT_CLIENT_ID=xxx
#         REDDIT_CLIENT_SECRET=xxx
#         REDDIT_USERNAME=xxx
#         REDDIT_PASSWORD=xxx   (app password if 2FA is on)
#       No creds? The script quietly uses pullpush/arctic-shift.
#   OUTPUT_DIR=~/Documents/Hermes Output/ADHD Research/Weekly Digests
#       Output: sweep/YYYY-MM-DD-sweep.md (+ .json)
#   WINDOW_DAYS=14        date window for Reddit items
#   STALE_WINDOW_DAYS=90   window for pullpush fallback items (stale index)
#   FEED_WINDOW_DAYS=30   date window for RSS feed items
#   PUBMED_RELDATE=60     PubMed recency window (days)
#   SUBREDDITS, QUERIES   override the defaults below (| -separated phrases)
#
# Exit codes: 0 = sweep written (partial source failures are tolerated
# and reported in the markdown), 1 = fatal (missing deps, render error).
# =====================================================================
set -uo pipefail

TODAY=$(date +%F)
UA="hermes-adhd-digest/0.1 (personal research assistant — local sweep, low volume)"

# ---------------------------------------------------------------- args
QUICK=0
while [ $# -gt 0 ]; do
  case "$1" in
    -q|--quick) QUICK=1 ;;
    -o|--output) OUTPUT_DIR="${2:-}"; shift ;;
    -h|--help) sed -n '2,38p' "$0"; exit 0 ;;
    *) echo "unknown arg: $1 (try --help)" >&2; exit 2 ;;
  esac
  shift
done

# -------------------------------------------------------------- config
command -v curl    >/dev/null || { echo "ERROR: curl required"    >&2; exit 1; }
command -v python3 >/dev/null || { echo "ERROR: python3 required (brew install python@3.12)" >&2; exit 1; }

OUTPUT_DIR=${OUTPUT_DIR:-"$HOME/Documents/Hermes Output/ADHD Research/Weekly Digests"}
ENV_FILE=${ENV_FILE:-"$HOME/.config/hermes/adhd-digest.env"}
WINDOW_DAYS=${WINDOW_DAYS:-14}
STALE_WINDOW_DAYS=${STALE_WINDOW_DAYS:-90}
FEED_WINDOW_DAYS=${FEED_WINDOW_DAYS:-30}
PUBMED_RELDATE=${PUBMED_RELDATE:-60}

SUBREDDITS=${SUBREDDITS:-"ADHD|adhdwomen|ADHD_Programmers|ExecutiveDysfunction"}
QUERIES=${QUERIES:-"executive dysfunction|task initiation|body doubling|hyperfocus"}
[ "$QUICK" = 1 ] && QUERIES="executive dysfunction|task initiation"
[ "$QUICK" = 1 ] && PUBMED_RELDATE=30

PUBMED_QUERY=${PUBMED_QUERY:-"ADHD AND (executive function OR executive dysfunction OR task initiation OR emotional dysregulation)"}
ARXIV_QUERY=${ARXIV_QUERY:-'all:"ADHD" AND (all:"executive function" OR all:"task initiation" OR all:"emotional dysregulation")'}

if [ "$QUICK" = 1 ]; then
  SWEEP_CAPS="fresh=5,kw=4,cmt=4,feed=8,pubmed=5,arxiv=3"
else
  SWEEP_CAPS="fresh=10,kw=8,cmt=8,feed=12,pubmed=10,arxiv=5"
fi

# arrays (avoid readarray/mapfile for macOS bash 3.2 compatibility)
SUBS=(); QS=()
IFS='|' read -r -a SUBS <<< "$SUBREDDITS"
IFS='|' read -r -a QS <<< "$QUERIES"
# comments are swept in the two busiest subs only (keeps mirror calls sane)
CMT_SUBS=("${SUBS[@]:0:2}")

mkdir -p "$OUTPUT_DIR/sweep"
OUTPUT_DIR=$(cd "$OUTPUT_DIR" && pwd)
CACHE="$OUTPUT_DIR/sweep/.cache/$TODAY"
STATUS_FILE="$CACHE/status.tsv"
OUT_MD="$OUTPUT_DIR/sweep/${TODAY}-sweep.md"
mkdir -p "$CACHE"
: > "$STATUS_FILE"
# clear leftovers from any previous crashed run on the same day
rm -f "$CACHE"/*.json "$CACHE"/*.xml 2>/dev/null

# ------------------------------------------------------------ helpers
log()    { printf '%s\n' "$*" >&2; }
status() { printf '%s\t%s\n' "$1" "$2" >> "$STATUS_FILE"; }

# fetch URL OUTFILE [extra curl args...] — 2 tries, fails on HTTP errors
fetch() {
  local url="$1" out="$2" attempt; shift 2
  for attempt in 1 2; do
    if curl -sS -f -m 30 -A "$UA" "$@" "$url" -o "$out"; then return 0; fi
    log "WARN: fetch failed (attempt $attempt): $url"
    sleep 10
  done
  return 1
}

# -------------------------------------------------------- reddit creds
REDDIT_MODE=0
REDDIT_TOKEN=""
if [ -f "$ENV_FILE" ]; then set -a; . "$ENV_FILE"; set +a; fi
if [ -n "${REDDIT_CLIENT_ID:-}" ] && [ -n "${REDDIT_CLIENT_SECRET:-}" ] \
   && [ -n "${REDDIT_USERNAME:-}" ] && [ -n "${REDDIT_PASSWORD:-}" ]; then
  log "Reddit credentials found — requesting OAuth token…"
  TOKEN_JSON="$CACHE/token.json"
  if curl -sS -f -m 30 -A "$UA" \
       -u "$REDDIT_CLIENT_ID:$REDDIT_CLIENT_SECRET" \
       -d "grant_type=password&username=$REDDIT_USERNAME&password=$REDDIT_PASSWORD" \
       "https://www.reddit.com/api/v1/access_token" -o "$TOKEN_JSON"; then
    REDDIT_TOKEN=$(python3 -c "import json;print(json.load(open('$TOKEN_JSON')).get('access_token',''))" 2>/dev/null)
    if [ -n "$REDDIT_TOKEN" ]; then
      REDDIT_MODE=1
      status "reddit-oauth" "OK: token acquired for u/$REDDIT_USERNAME"
    else
      status "reddit-oauth" "FAIL: no token in response — using archive mirrors"
    fi
  else
    status "reddit-oauth" "FAIL: token request failed — using archive mirrors"
  fi
  [ "$REDDIT_MODE" = 1 ] || log "WARN: falling back to pullpush.io / arctic-shift (no auth)"
else
  status "reddit-oauth" "skipped: no credentials in $ENV_FILE"
fi
MODE_LABEL=$([ "$REDDIT_MODE" = 1 ] && echo "Reddit script app (OAuth)" || echo "archive mirrors (no Reddit credentials)")

# ----------------------------------------------------------- reddit: fresh
sweep_fresh() {
  local sub="$1" out
  if [ "$REDDIT_MODE" = 1 ]; then
    out="$CACHE/fresh_oauth_${sub}.json"
    if fetch "https://oauth.reddit.com/r/$sub/new" "$out" -G \
         -H "Authorization: bearer $REDDIT_TOKEN" \
         --data-urlencode "limit=25" --data-urlencode "raw_json=1"; then
      status "reddit-oauth" "OK: fresh r/$sub"
      sleep 1.2
      return
    fi
    status "reddit-oauth" "FAIL: fresh r/$sub — fallback pullpush"
  fi
  out="$CACHE/fresh_arctic_${sub}.json"
  if fetch "https://arctic-shift.photon-reddit.com/api/posts/search" "$out" -G \
       --data-urlencode "subreddit=$sub" --data-urlencode "limit=25" \
       --data-urlencode "sort=desc"; then
    status "arctic-shift" "OK: fresh r/$sub"
  else
    sleep 5   # pullpush: reliable but its index lags weeks — historical fallback
    if fetch "https://api.pullpush.io/reddit/search/submission/" "$CACHE/fresh_pullpush_${sub}.json" -G \
         --data-urlencode "subreddit=$sub" --data-urlencode "size=25" \
         --data-urlencode "sort_type=created_utc" --data-urlencode "sort=desc"; then
      status "pullpush.io" "FALLBACK (historical): fresh r/$sub"
    else
      status "pullpush.io" "FAIL: fresh r/$sub"
    fi
  fi
  sleep 2
}

# ------------------------------------------------------- reddit: keywords
sweep_kw() {
  local i="$1" q="$2" sub="$3" out
  if [ "$REDDIT_MODE" = 1 ]; then
    out="$CACHE/kw_oauth_${i}_${sub}.json"
    if fetch "https://oauth.reddit.com/search" "$out" -G \
         -H "Authorization: bearer $REDDIT_TOKEN" \
         --data-urlencode "q=$q" --data-urlencode "subreddit=$sub" \
         --data-urlencode "restrict_sr=on" --data-urlencode "sort=new" \
         --data-urlencode "t=month" --data-urlencode "limit=25" \
         --data-urlencode "raw_json=1"; then
      status "reddit-oauth" "OK: posts '$q' r/$sub"
      sleep 1.2
      return
    fi
    status "reddit-oauth" "FAIL: posts '$q' r/$sub — fallback pullpush"
  fi
  out="$CACHE/kw_arctic_${i}_${sub}.json"
  if fetch "https://arctic-shift.photon-reddit.com/api/posts/search" "$out" -G \
       --data-urlencode "subreddit=$sub" --data-urlencode "query=$q" \
       --data-urlencode "limit=25"; then
    status "arctic-shift" "OK: posts '$q' r/$sub"
  else
    sleep 5
    if fetch "https://api.pullpush.io/reddit/search/submission/" "$CACHE/kw_pullpush_${i}_${sub}.json" -G \
         --data-urlencode "subreddit=$sub" --data-urlencode "q=$q" \
         --data-urlencode "size=25" --data-urlencode "sort_type=created_utc" \
         --data-urlencode "sort=desc"; then
      status "pullpush.io" "FALLBACK (historical): posts '$q' r/$sub"
    else
      status "pullpush.io" "FAIL: posts '$q' r/$sub"
    fi
  fi
  sleep 2
}

# Reddit's API can't keyword-search comments, so comments always come
# from the archives (arctic-shift primary via body=, pullpush fallback),
# and only in the two busiest subs to keep the call count polite.
sweep_comments() {
  local i="$1" q="$2" sub
  for sub in "${CMT_SUBS[@]}"; do
    if fetch "https://arctic-shift.photon-reddit.com/api/comments/search" "$CACHE/cmt_arctic_${i}_${sub}.json" -G \
         --data-urlencode "subreddit=$sub" --data-urlencode "body=$q" \
         --data-urlencode "limit=25"; then
      status "arctic-shift" "OK: comments '$q' r/$sub"
    else
      sleep 5
      if fetch "https://api.pullpush.io/reddit/search/comment/" "$CACHE/cmt_pullpush_${i}_${sub}.json" -G \
           --data-urlencode "subreddit=$sub" --data-urlencode "q=$q" \
           --data-urlencode "size=25" --data-urlencode "sort_type=created_utc" \
           --data-urlencode "sort=desc"; then
        status "pullpush.io" "FALLBACK (historical): comments '$q' r/$sub"
      else
        status "pullpush.io" "FAIL: comments '$q' r/$sub"
      fi
    fi
    sleep 2
  done
}

# ------------------------------------------------------------ RSS feeds
sweep_feeds() {
  if fetch "https://chadd.org/feed/" "$CACHE/rss_chadd.xml"; then
    status "CHADD RSS" "OK"
  else
    status "CHADD RSS" "FAIL: could not fetch"
  fi
  sleep 1
  if fetch "https://www.additudemag.com/feed/" "$CACHE/rss_additude.xml"; then
    status "ADDitude RSS" "OK"
  else
    status "ADDitude RSS" "FAIL: could not fetch"
  fi
}

# -------------------------------------------------------------- PubMed
sweep_pubmed() {
  if ! fetch "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/esearch.fcgi" "$CACHE/pubmed_esearch.json" -G \
       --data-urlencode "db=pubmed" --data-urlencode "term=$PUBMED_QUERY" \
       --data-urlencode "reldate=$PUBMED_RELDATE" --data-urlencode "datetype=edat" \
       --data-urlencode "retmax=12" --data-urlencode "sort=date" \
       --data-urlencode "retmode=json"; then
    status "PubMed" "FAIL: esearch failed"
    return
  fi
  local ids
  ids=$(python3 -c "
import json
j = json.load(open('$CACHE/pubmed_esearch.json'))
print(','.join(j['esearchresult'].get('idlist', [])))" 2>/dev/null)
  if [ -z "$ids" ]; then
    status "PubMed" "OK: 0 results in window"
    return
  fi
  if fetch "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi" "$CACHE/pubmed_efetch.xml" -G \
       --data-urlencode "db=pubmed" --data-urlencode "id=$ids" \
       --data-urlencode "retmode=xml" --data-urlencode "rettype=abstract"; then
    status "PubMed" "OK: esearch+efetch, $(( $(echo "$ids" | tr ',' '\n' | wc -l | tr -d ' ') )) papers"
  else
    status "PubMed" "FAIL: efetch failed"
  fi
  sleep 1
}

# --------------------------------------------------------------- arXiv
sweep_arxiv() {
  if fetch "https://export.arxiv.org/api/query" "$CACHE/arxiv.xml" -G \
       --data-urlencode "search_query=$ARXIV_QUERY" \
       --data-urlencode "sortBy=submittedDate" --data-urlencode "sortOrder=descending" \
       --data-urlencode "max_results=5"; then
    status "arXiv" "OK"
  else
    status "arXiv" "FAIL: could not fetch"
  fi
}

# ================================================================= MAIN
log "adhd-digest.sh — $TODAY (mode: $MODE_LABEL)"
log "cache: $CACHE"

for sub in "${SUBS[@]}"; do sweep_fresh "$sub"; done
for i in "${!QS[@]}"; do
  for sub in "${SUBS[@]}"; do sweep_kw "$i" "${QS[$i]}" "$sub"; done
  sweep_comments "$i" "${QS[$i]}"
done
sweep_feeds
sweep_pubmed
sweep_arxiv

# prune caches older than 60 days
find "$OUTPUT_DIR/sweep/.cache" -mindepth 1 -maxdepth 1 -type d -mtime +60 -exec rm -rf {} + 2>/dev/null

# -------------------------------------------------------------- render
export SWEEP_QUERIES="$(IFS=$'\t'; echo "${QS[*]}")"
export SWEEP_SUBS="$(IFS=$'\t'; echo "${SUBS[*]}")"
export SWEEP_WINDOW_DAYS="$WINDOW_DAYS"
export SWEEP_STALE_WINDOW_DAYS="$STALE_WINDOW_DAYS"
export SWEEP_FEED_WINDOW_DAYS="$FEED_WINDOW_DAYS"
export SWEEP_PUBMED_RELDATE="$PUBMED_RELDATE"
export SWEEP_CAPS="$SWEEP_CAPS"

python3 - "$CACHE" "$OUT_MD" "$STATUS_FILE" "$MODE_LABEL" "$TODAY" <<'PY'
import sys, os, re, glob, json, html
import datetime as dt
import email.utils
import xml.etree.ElementTree as ET

cache_dir, out_md, status_file, mode_label, today = sys.argv[1:6]

queries = os.environ.get("SWEEP_QUERIES", "").split("\t")
subs = os.environ.get("SWEEP_SUBS", "").split("\t")
window_days = int(os.environ.get("SWEEP_WINDOW_DAYS", "14"))
stale_window_days = int(os.environ.get("SWEEP_STALE_WINDOW_DAYS", "90"))
feed_window_days = int(os.environ.get("SWEEP_FEED_WINDOW_DAYS", "30"))
pubmed_reldate = os.environ.get("SWEEP_PUBMED_RELDATE", "60")
caps = {}
for kv in os.environ.get("SWEEP_CAPS", "").split(","):
    if "=" in kv:
        k, v = kv.split("=", 1)
        caps[k] = int(v)
def cap(kind):
    return caps.get(kind, 10)

now_ts = dt.datetime.now(dt.timezone.utc).timestamp()

# ---- relevance & spam heuristics (light touch: this is a *sweep*, the
#      LLM synthesis step does the real curation) ----
RELEVANCE = [
    "executive dysfunction", "executive function", "task initiation",
    "body double", "hyperfocus", "time blind", "procrastinat", "motivat",
    "dopamine", "medication", "stimulant", "strateg", "tips", "tools",
    "routine", "habit", "working memory", "overwhelm", "productiv",
    "focus", "distract", "emotional dysregulat", "rejection sensitiv",
    "rsd", "burnout", "pomodoro", "planner", "coach", "coping", "hack",
    "advice", "help", "struggl", "anyone else", "how do you",
]
SPAM = [
    "discount code", "affiliate", "buy my", "sign up for", "my course",
    "my ebook", "patreon", "gumroad", "giveaway", "sub4sub", "onlyfans",
    "crypto", "telegram group", "casino", "betting",
]
SHORTLINK = re.compile(r"https?://(bit\.ly|tinyurl\.com|goo\.gl|t\.co|rb\.gy)/")

def flat(s):
    return re.sub(r"\s+", " ", s or "").strip()

def relevance(t, x):
    t, x = (t or "").lower(), (x or "").lower()
    return sum(2 * t.count(k) + x.count(k) for k in RELEVANCE)

def is_spam(t, x, u):
    blob = ((t or "") + " " + (x or "")).lower()
    return any(s in blob for s in SPAM) or bool(SHORTLINK.search(u or ""))

items = []
def add(label, kind, src, title, text, url, ts, score=None, ncom=None, meta=None):
    meta = list(meta or [])
    if src == "pullpush":
        meta.append("pullpush archive (historical)")
    items.append(dict(label=label, kind=kind, src=src, title=flat(title), text=flat(text),
                      url=(url or "").strip(), ts=ts, score=score, ncom=ncom,
                      meta=meta))

# ---- reddit JSON files (pullpush / arctic-shift / oauth) ----
file_re = re.compile(r"^(fresh|kw|cmt)_(pullpush|arctic|oauth)(?:_(\d+))?_([^.]+)\.json$")
for path in sorted(glob.glob(os.path.join(cache_dir, "*.json"))):
    m = file_re.match(os.path.basename(path))
    if not m:
        continue
    kind, src, qidx, sub = m.group(1), m.group(2), m.group(3), m.group(4)
    try:
        j = json.load(open(path))
    except Exception:
        continue
    if src == "oauth":
        data = [c.get("data") or {} for c in (j.get("data") or {}).get("children", [])]
    else:
        data = j.get("data") or []
    q = queries[int(qidx)] if qidx is not None and int(qidx) < len(queries) else ""
    if kind == "cmt":
        label = 'comments — "%s" — r/%s' % (q, sub)
    elif kind == "kw":
        label = 'posts — "%s" — r/%s' % (q, sub)
    else:
        label = "fresh posts — r/%s" % sub
    for d in data:
        if not isinstance(d, dict):
            continue
        if kind == "cmt":
            title, text = "", d.get("body") or ""
            url = "https://www.reddit.com" + (d.get("permalink") or "")
        else:
            title, text = d.get("title") or "", d.get("selftext") or ""
            url = ("https://www.reddit.com" + d["permalink"]) if d.get("permalink") else (d.get("url") or "")
        # skip mod-removed / deleted placeholders
        if (title or "").strip() in ("[removed]", "[deleted]") or \
           (text or "").strip() in ("[removed]", "[deleted]"):
            continue
        add(label, kind, src, title, text, url, d.get("created_utc"),
            d.get("score"), None if kind == "cmt" else d.get("num_comments"),
            meta=[sub])

# ---- RSS feeds ----
def parse_rss(path, label):
    try:
        root = ET.parse(path).getroot()
    except Exception:
        return
    for it in root.findall(".//item"):
        title = flat(it.findtext("title"))
        link = flat(it.findtext("link"))
        desc = re.sub(r"<[^>]+>", " ", it.findtext("description") or "")
        pub = it.findtext("pubDate") or ""
        ts = None
        try:
            ts = email.utils.parsedate_to_datetime(pub).timestamp()
        except Exception:
            pass
        if title or link:
            add(label, "feed", None, title, flat(desc), link, ts)

rss_chadd = os.path.join(cache_dir, "rss_chadd.xml")
if os.path.exists(rss_chadd):
    parse_rss(rss_chadd, "CHADD — latest articles")
rss_add = os.path.join(cache_dir, "rss_additude.xml")
if os.path.exists(rss_add):
    parse_rss(rss_add, "ADDitude — latest articles")

# ---- PubMed efetch XML ----
pmed = os.path.join(cache_dir, "pubmed_efetch.xml")
if os.path.exists(pmed):
    try:
        root = ET.parse(pmed).getroot()
    except Exception:
        root = None
    if root is not None:
        for art in root.findall(".//PubmedArticle"):
            pmid = flat(art.findtext(".//PMID"))
            title = flat(art.findtext(".//ArticleTitle"))
            journal = flat(art.findtext(".//Journal/Title"))
            year = flat(art.findtext(".//PubDate/Year"))
            abstract = " ".join(flat("".join(ab.itertext()))
                                 for ab in art.findall(".//AbstractText"))
            add("PubMed — recent papers (last %sd)" % pubmed_reldate, "pubmed", None,
                title, abstract, "https://pubmed.ncbi.nlm.nih.gov/%s/" % pmid,
                None, meta=[x for x in (journal, year) if x])

# ---- arXiv Atom ----
ax = os.path.join(cache_dir, "arxiv.xml")
if os.path.exists(ax):
    try:
        root = ET.parse(ax).getroot()
        ns = {"a": "http://www.w3.org/2005/Atom"}
        for e in root.findall("a:entry", ns):
            title = flat(e.findtext("a:title", "", ns))
            summary = flat(e.findtext("a:summary", "", ns))
            link = flat(e.findtext("a:id", "", ns))
            pub = flat(e.findtext("a:published", "", ns))
            ts = None
            try:
                ts = dt.datetime.fromisoformat(pub).timestamp()
            except Exception:
                pass
            add("arXiv — recent preprints", "arxiv", None, title, summary, link, ts)
    except Exception:
        pass

# ---- filter: dedupe, spam, date windows, relevance ----
seen, kept = set(), []
for it in items:
    u = it["url"]
    if u and u in seen:
        continue
    if u:
        seen.add(u)
    if is_spam(it["title"], it["text"], u):
        continue
    if it["kind"] == "cmt" and len(it["text"]) < 30:
        continue
    if it["ts"]:
        age = now_ts - it["ts"]
        if age < -86400:            # future-dated garbage
            continue
        if it["kind"] == "feed" and age > feed_window_days * 86400:
            continue
        if it["kind"] in ("fresh", "kw", "cmt"):
            w = stale_window_days if it["src"] == "pullpush" else window_days
            if age > w * 86400:
                continue
    if it["kind"] == "fresh" and relevance(it["title"], it["text"]) < 1:
        continue
    kept.append(it)

# ---- group by label, sort newest first, apply per-kind caps ----
groups = {}
for it in kept:
    groups.setdefault(it["label"], []).append(it)
final = []
for label, lst in groups.items():
    lst.sort(key=lambda x: (x["ts"] is None, -(x["ts"] or 0)))
    final.append((label, lst[:cap(lst[0]["kind"])]))

# ---- render markdown ----
def date_of(ts):
    if not ts:
        return ""
    return dt.datetime.fromtimestamp(ts, dt.timezone.utc).strftime("%Y-%m-%d")

def snippet(text, n=280):
    if not text:
        return ""
    return text[:n].rsplit(" ", 1)[0] + ("…" if len(text) > n else "")

health = {}
if os.path.exists(status_file):
    for line in open(status_file):
        line = line.rstrip()
        if not line or "\t" not in line:
            continue
        k, v = line.split("\t", 1)
        health.setdefault(k, []).append(v.replace("|", "/"))

L = []
L.append("# ADHD Research Sweep — %s" % today)
L.append("")
L.append("> Generated %s · mode: **%s** · window: %sd (historical pullpush fallback: %sd) · %s subreddits · %s queries"
         % (today, mode_label, window_days, stale_window_days, len(subs), len(queries)))
L.append("> Raw cache (JSON/XML per source): `%s`" % cache_dir)
L.append("")
L.append("## Fetch health")
L.append("")
if health:
    L.append("| source | result |")
    L.append("| --- | --- |")
    for k in sorted(health):
        L.append("| %s | %s |" % (k, " · ".join(health[k])))
else:
    L.append("(no fetch status recorded)")
L.append("")
L.append("## Sweep")
L.append("")
total = 0
for label, lst in final:
    total += len(lst)
    L.append("### %s (%d)" % (label, len(lst)))
    L.append("")
    for n, it in enumerate(lst, 1):
        t = it["title"] or it["text"][:80]
        meta = [x for x in [date_of(it["ts"])] + it["meta"] if x]
        if it["score"] is not None:
            meta.append("score %s" % it["score"])
        if it["ncom"] is not None:
            meta.append("%s comments" % it["ncom"])
        L.append("%d. **%s**%s" % (n, t, (" · " + " · ".join(meta)) if meta else ""))
        if it["url"]:
            L.append("   <%s>" % it["url"])
        snip = snippet(it["text"])
        if snip:
            L.append("   > %s" % snip)
        L.append("")
L.append("---")
L.append("")
L.append("**%s items kept** across %s sections (deduped, spam-filtered, date-windowed)."
         % (total, len(final)))
L.append("")
L.append("*Hermes synthesis step: turn this sweep into the weekly digest — 3–5 key findings, "
         "2–3 new tools/techniques, 1 actionable technique to try, each with source links.*")

os.makedirs(os.path.dirname(out_md), exist_ok=True)
open(out_md, "w").write("\n".join(L) + "\n")

# JSON sidecar (machine-readable for the Hermes synthesis step)
flat_kept = []
for label, lst in final:
    for it in lst:
        flat_kept.append({k: it[k] for k in
                          ("label", "kind", "src", "title", "text", "url", "ts", "score", "ncom", "meta")})
json.dump(flat_kept, open(os.path.splitext(out_md)[0] + ".json", "w"), indent=1)

print("items kept: %d" % total)
print("sections:   %d" % len(final))
PY

rc=$?
if [ $rc -ne 0 ]; then
  log "ERROR: render step failed (exit $rc)"
  exit 1
fi
log "Sweep written: $OUT_MD"
log "JSON sidecar:  ${OUT_MD%.md}.json"
