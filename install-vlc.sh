#!/bin/bash

set -e

# Arch splits VLC's codecs into separate packages and vlc does not depend on the
# FFmpeg one. Without it VLC cannot decode H.264.
omarchy-pkg-add vlc vlc-plugin-ffmpeg
