#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/lib/omarchy-plugin.sh"

LOCAL_BIN="$HOME/.local/bin"
ASKPASS="$LOCAL_BIN/sudo-askpass"
CLAUDE_DIR="$HOME/.claude"
CLAUDE_SETTINGS="$CLAUDE_DIR/settings.json"
CLAUDE_MD="$CLAUDE_DIR/CLAUDE.md"
SNIPPET="$SCRIPT_DIR/claude/CLAUDE-sudo.md"
BLOCK_START="<!-- omarchy-supplement:sudo:start -->"
BLOCK_END="<!-- omarchy-supplement:sudo:end -->"

# Claude Code's Bash tool has no TTY, so plain sudo cannot ask for a password.
# sudo -A hands the prompt to a zenity dialog instead. zenity is only on this
# machine as a Steam dependency, so it is installed explicitly.
omarchy-pkg-add zenity jq

mkdir -p "$LOCAL_BIN" "$CLAUDE_DIR"
install_if_changed "$SCRIPT_DIR/claude/bin/sudo-askpass" "$ASKPASS"

# Claude Code rewrites settings.json itself, so merge the one key rather than
# shipping a copy of the file.
settings_current='{}'
[ -f "$CLAUDE_SETTINGS" ] && settings_current="$(cat "$CLAUDE_SETTINGS")"
settings_new="$(jq --arg askpass "$ASKPASS" '.env = ((.env // {}) + {SUDO_ASKPASS: $askpass})' <<<"$settings_current")"

if [ "$(jq -S . <<<"$settings_current")" = "$(jq -S . <<<"$settings_new")" ]; then
    echo "SUDO_ASKPASS already set in $CLAUDE_SETTINGS"
else
    echo "Setting SUDO_ASKPASS in $CLAUDE_SETTINGS"
    printf '%s\n' "$settings_new" >"$CLAUDE_SETTINGS"
fi

# The instructions live between markers so a re-run replaces them in place
# instead of appending a second copy, and the rest of CLAUDE.md is left alone.
claude_md_current=""
[ -f "$CLAUDE_MD" ] && claude_md_current="$(cat "$CLAUDE_MD")"
claude_md_block="$(printf '%s\n%s\n%s' "$BLOCK_START" "$(cat "$SNIPPET")" "$BLOCK_END")"

if grep -qxF "$BLOCK_START" <<<"$claude_md_current"; then
    # Passed through ENVIRON, not -v: awk -v expands backslash escapes in the value.
    claude_md_new="$(BLOCK="$claude_md_block" awk -v start="$BLOCK_START" -v end="$BLOCK_END" '
        $0 == start { print ENVIRON["BLOCK"]; skipping = 1; next }
        skipping && $0 == end { skipping = 0; next }
        !skipping
    ' <<<"$claude_md_current")"
elif [ -n "$claude_md_current" ]; then
    claude_md_new="$claude_md_current"$'\n\n'"$claude_md_block"
else
    claude_md_new="$claude_md_block"
fi

if [ "$claude_md_current" = "$claude_md_new" ]; then
    echo "Sudo instructions already up to date in $CLAUDE_MD"
else
    echo "Writing sudo instructions to $CLAUDE_MD"
    printf '%s\n' "$claude_md_new" >"$CLAUDE_MD"
fi

echo "Claude sudo setup complete! New Claude Code sessions pick up SUDO_ASKPASS."
