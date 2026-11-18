# Sudo

- Plain `sudo` cannot prompt for a password in the Bash tool. When a command needs root, run it as `SUDO_REASON="<what and why>" sudo -A <cmd>` with a generous timeout. `SUDO_ASKPASS` is set in `~/.claude/settings.json` and points to `~/.local/bin/sudo-askpass`, a zenity dialog where I type my password.
- Always set `SUDO_REASON` to a short plain-text reason, e.g. "Installing package xyz" or "Restarting service xyz". The dialog shows markup literally, so no HTML.
