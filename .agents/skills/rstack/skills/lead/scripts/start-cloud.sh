#!/bin/sh
# Start one cloud worker and print its session id and link.
# Usage: start-cloud.sh brief-file   (run from the repository root)
# claude --cloud wants a terminal, which expect provides. This never answers a
# question: if claude asks one, it stops with exit code 3 so a person can answer.
[ -f "$1" ] || { echo "usage: $0 brief-file" >&2; exit 64; }
command -v expect >/dev/null || { echo "expect is not installed" >&2; exit 69; }
# The first line keeps a brief that starts with a dash from being read as an option.
BRIEF=$(printf 'Your task:\n'; cat "$1"); export BRIEF
out=$(expect -c '
  set timeout 120
  log_user 1
  spawn -noecho claude --cloud $env(BRIEF)
  expect {
    -re {[Ee]sc(?:\u001b\[[0-9;?]*[a-zA-Z]|[^a-z]){0,40}to(?:\u001b\[[0-9;?]*[a-zA-Z]|[^a-z]){0,40}[Cc]ancel} { exit 3 }
    timeout { exit 4 }
    eof { exit [lindex [wait] 3] }
  }' 2>&1)
code=$?
esc=$(printf '\033')
printf '%s\n' "$out" | tr -d '\r' | sed "s/${esc}\[[0-9;?]*[a-zA-Z]/ /g; s/${esc}[^ ]*//g" | grep -v '^ *$'
# Success means a link was printed. Anything else must not look like a start.
if [ "$code" = 0 ]; then
  case $out in *claude.ai/code/*) ;; *) code=5 ;; esac
fi
case $code in
  3) echo "ASKS: claude asked the question above. Nothing was started. The person must answer it once in their own terminal." ;;
  4) echo "TIMEOUT: claude did not finish in 2 minutes. Check claude.ai/code before trying again." ;;
  5) echo "UNCLEAR: claude ended without a session link. Check claude.ai/code before trying again." ;;
esac
exit $code
