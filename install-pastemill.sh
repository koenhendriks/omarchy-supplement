#!/bin/bash

set -e

# Pastemill treats the formatters as optional and only names the missing package
# once you paste something that needs it. They go in before it.
echo "Installing Pastemill's formatters"
omarchy-pkg-add prettier taplo-cli shfmt python-sqlparse libxml2

# Mago formats PHP. Through mise rather than the AUR, where it builds from source.
if ! command -v mago >/dev/null 2>&1; then
    echo "Installing Mago"
    mise use -g mago
fi

# The tray icon starts at the next login from /etc/xdg/autostart.
echo "Installing Pastemill"
omarchy-pkg-aur-add pastemill

echo "Pastemill setup complete!"
