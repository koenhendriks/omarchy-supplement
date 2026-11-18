#!/bin/bash

set -e

echo "Installing Vox"
omarchy-pkg-aur-add vox

# The package ships vox.service disabled: on starts the Vox Microphone now and
# enables it at login. Enabling an enabled service changes nothing, so a second
# run is a no-op. The tray starts at the next login from /etc/xdg/autostart.
echo "Turning the Vox Microphone on"
vox on

echo "Vox setup complete!"
