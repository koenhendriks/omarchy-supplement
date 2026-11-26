#!/bin/bash

set -e

if ! command -v vox >/dev/null 2>&1; then
    echo "vox not found"
    echo "Run ./install-vox.sh first"
    exit 1
fi

if ! command -v opendeck >/dev/null 2>&1; then
    echo "opendeck not found"
    echo "Run ./install-opendeck.sh first"
    exit 1
fi

# Copies the plugin out of the installed vox, replacing an older copy, so a
# re-run after a Vox update brings the plugin up to date. It works before
# OpenDeck's first start too; a running OpenDeck loads it on its next start.
echo "Installing the Vox plugin into OpenDeck"
vox opendeck install

echo "Vox OpenDeck plugin setup complete!"
