# tmux-status — minimal top-right status strip + fzf window picker.
#
# Source it from your tmux config:
#     source-file ~/.tmux/plugins/tmux-status/tmux-status.tmux
#
# shortcut: every script path below is fixed to ~/.tmux/plugins/tmux-status; re-point
# them if the repo is installed anywhere else, or the status bar just renders empty.

set -g status on
set -g status-position top
# Terminal's own background for the bar, with tmux's theme accent so the text stands off it.
set -g status-style 'bg=default,fg=themegreen'
set -g status-interval 1

# tmux ships monitor-activity off, so window_activity_flag would never be set
# and the marker would only ever fire on bells.
setw -g monitor-activity on

# tmux draws "[session]" plus the window list from its built-in status-format[0],
# so overriding that format is what leaves exactly the three tokens, right-aligned.
# (Setting status-left to "" would not: an empty value resets an option to its default.)
# bin/status renders all three tokens because their colours are hashed from the text.
# The trailing spaces are the strip's placeholder: same width as "██ ", so the
# tokens don't shift when the strip appears after prefix is pressed.
set -g status-format[0] '#[align=right]#{?client_prefix,#[fg=themeyellow]██ #[default],   }#(sh ~/.tmux/plugins/tmux-status/bin/status)'

# bin/pick is deliberately left unbound: `prefix f` stays tmux's own find-window.
# To use it, bind it yourself, e.g.:
#     bind-key C-f display-popup -E -w 70% -h 40% "~/.tmux/plugins/tmux-status/bin/pick"

# No session binding here on purpose: tmux's stock `prefix s` is already
# `choose-tree -Zs`, and rebinding it would drop the -Zs.