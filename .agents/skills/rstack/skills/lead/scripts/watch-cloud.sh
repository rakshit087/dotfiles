#!/bin/sh
# Wait until a cloud worker pushes a commit that starts with DONE: or QUESTION:.
# Usage: watch-cloud.sh [-t minutes] branch[=sha-already-handled] ...
# Exits 0 with one line per branch that has news, 2 if time runs out,
# 69 if the remote cannot be reached at the start.
minutes=90
if [ "$1" = "-t" ]; then minutes=$2; shift 2; fi
[ $# -gt 0 ] || { echo "usage: $0 [-t minutes] branch[=sha] ..." >&2; exit 64; }
git ls-remote -q origin HEAD >/dev/null || { echo "cannot reach origin" >&2; exit 69; }
every=${WATCH_EVERY:-60}
end=$(( $(date +%s) + minutes * 60 ))

while :; do
  news=0
  for item in "$@"; do
    branch=${item%%=*}
    seen=; case $item in *=*) seen=${item#*=} ;; esac
    git fetch -q origin "+refs/heads/$branch:refs/remotes/origin/$branch" 2>/dev/null || continue
    sha=$(git rev-parse "refs/remotes/origin/$branch")
    [ "$sha" = "$seen" ] && continue
    subject=$(git log -1 --format=%s "$sha")
    case $subject in
      DONE:*|QUESTION:*) echo "$branch $sha $subject"; news=1 ;;
    esac
  done
  [ $news -eq 1 ] && exit 0
  if [ "$(date +%s)" -ge "$end" ]; then
    echo "TIMEOUT after $minutes minutes, no news from: $*"
    exit 2
  fi
  sleep "$every"
done
