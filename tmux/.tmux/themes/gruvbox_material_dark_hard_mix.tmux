# gruvbox-material dark, hard background, mix foreground.
# Styles only, laid out like the token themes; colors come from the plugin's
# StatusLine, Title, Identifier, WinSeparator, Pmenu and Visual highlights.

# Status bar
set -g status-style "bg=#282828,fg=#e2cca9"
set -g status-left-style "bg=#282828,fg=#f28534,bold"
set -g status-right-style "bg=#282828,fg=#a89984"

# Window status
setw -g window-status-style "bg=#282828,fg=#a89984"
setw -g window-status-current-style "bg=#282828,fg=#80aa9e,bold"
setw -g window-status-activity-style "bg=#282828,fg=#e9b143"
setw -g window-status-bell-style "bg=#282828,fg=#f2594b"

# Pane borders
set -g pane-border-style "fg=#504945"
set -g pane-active-border-style "fg=#a89984"

# Messages
set -g message-style "bg=#3c3836,fg=#e2cca9"
set -g message-command-style "bg=#3c3836,fg=#e2cca9"

# Copy mode
setw -g mode-style "bg=#3c3836,fg=#e2cca9"

# Clock
setw -g clock-mode-colour "#f28534"

# Display panes
set -g display-panes-active-colour "#f28534"
set -g display-panes-colour "#a89984"
