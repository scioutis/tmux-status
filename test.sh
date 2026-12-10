#!/bin/sh
# Self-check for bin/status: the "!" marker must follow the bell/activity flags.
# Runs against a throwaway tmux server on its own socket; never touches a live one.
set -eu
cd "$(dirname "$0")"

sock=tmux-status-selftest
real_tmux=$(command -v tmux)
tmp=$(mktemp -d)
trap 'tmux -L "$sock" kill-server 2>/dev/null || true; rm -rf "$tmp"' EXIT

# bin/status calls bare `tmux`; this shim points that at the scratch socket.
printf '#!/bin/sh\nexec %s -L %s "$@"\n' "$real_tmux" "$sock" >"$tmp/tmux"
chmod +x "$tmp/tmux"
PATH="$tmp:$PATH"; export PATH

tmux -L "$sock" -f /dev/null new-session -d -s t -n w1 'sleep 60'
tmux -L "$sock" new-window -t t -n w2 'sleep 60'
tmux -L "$sock" select-window -t t:w1
sleep 1

fail() { printf 'FAIL: %s\n  got: %s\n' "$1" "$2" >&2; exit 1; }

out=$(./bin/status)
case "$out" in
*"#[fg=theme"*) ;;
*) fail "tokens carry no colour" "$out" ;;
esac
case "$out" in
*']2#[default]'*) ;;
*) fail "no window flagged, so no marker expected" "$out" ;;
esac

# Bell in a window that is not current sets window_bell_flag.
printf '\a' >"$(tmux -L "$sock" display -p -t t:w2 '#{pane_tty}')"
sleep 1
out=$(./bin/status)
case "$out" in
*']2!#[default]'*) ;;
*) fail "window flagged, so marker expected" "$out" ;;
esac

echo "ok"