#!/bin/bash

# Sudo, once, for the whole run. omarchy-sudo-passwordless drops a NOPASSWD rule in
# /etc/sudoers.d and arms a systemd timer to delete it again.
#
# That timer is what makes this safe to do from a script. A guard clause in any
# sourced script can `exit 1` and take the whole run with it, skipping the
# tear-down at the bottom of this file and the rule still expires on its own.
#
# The rule file and timer names are omarchy's private business (the file is keyed
# by uid, the timer carries a random token), so everything goes through
# `--active` and `--disable` instead of looking at /etc/sudoers.d ourselves.
SUDO_MINUTES=10
SUDO_NOPASSWD_WAS_ENABLED=false

if omarchy-sudo-passwordless --active; then
    SUDO_NOPASSWD_WAS_ENABLED=true
    echo "Passwordless sudo is already on, extending it to $SUDO_MINUTES minutes for this run"
else
    echo "Turning passwordless sudo on for $SUDO_MINUTES minutes so the run does not stop to ask"
fi

omarchy-sudo-passwordless "$SUDO_MINUTES"

if ! omarchy-sudo-passwordless --active; then
    echo "Passwordless sudo is not active, so this run would keep stopping for a password"
    echo "Re-run and confirm the prompt, or raise timestamp_timeout yourself"
    exit 1
fi

# Install all packages in order
. ./copy-resources.sh
. ./install-snap-pac.sh
. ./remove-webapps.sh
. ./remove-preinstalled.sh
. ./install-cronie.sh
. ./install-screensaver.sh
. ./install-bind.sh
. ./install-nmap.sh
. ./install-lsof.sh
. ./install-nano.sh
. ./install-vlc.sh
. ./install-vorbis-tools.sh
. ./install-ark.sh
. ./install-bitwarden.sh
. ./install-1password.sh
. ./install-phpstorm.sh
. ./install-datagrip.sh
. ./install-sublime-text.sh
. ./install-dev-laravel.sh
. ./install-php-pie.sh
. ./install-php-extensions.sh
. ./install-yarn.sh
. ./install-nextcloud.sh
. ./install-glab.sh
. ./install-claude-sessions.sh
. ./install-claude-sudo.sh
. ./install-kanso.sh
. ./install-pastemill.sh
. ./install-jira-cli.sh
. ./install-sentry-cli.sh
. ./install-whatsapp.sh
. ./install-telegram.sh
. ./install-teams.sh
. ./install-vox.sh
. ./install-outlook.sh
. ./install-slack.sh
. ./install-slackcli.sh
. ./install-yaak.sh
. ./install-wifiman.sh
. ./install-opendeck.sh
. ./install-vox-opendeck.sh
. ./install-logiops.sh
. ./install-chrome-profiles.sh
. ./install-le-ca.sh
. ./install-openvpn.sh
. ./install-strongswan.sh
. ./install-vpn.sh
. ./install-video-accel.sh
. ./install-hyprland-overrides.sh
. ./install-omasnap.sh
. ./install-omarchy-bar.sh
. ./install-omarchy-notifications.sh
. ./install-omarchy-workspaces.sh
. ./install-omarchy-tray.sh
. ./install-omarchy-calculator-plugin.sh
. ./install-omarchy-spotify-plugin.sh
. ./install-omarchy-shell.sh
. ./install-omarchy-jira-plugin.sh
. ./enable-sshd.sh

# Only turn it back off if this script turned it on. If it was already on, it is
# not ours to switch off -- and its timer will see to it either way.
#
# `--disable` revokes with a single `sudo -n`, so it does not ask for a password on
# the way out, and it is a no-op if the rule already expired.
if [ "$SUDO_NOPASSWD_WAS_ENABLED" = false ]; then
    omarchy-sudo-passwordless --disable ||
        echo "Could not turn passwordless sudo off, leaving it to its expiry timer"
fi
