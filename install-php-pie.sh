#!/bin/bash

set -e

# PIE used to be the release phar dropped in /usr/local/bin, which pacman does not
# track and which comes before /usr/bin on PATH, so a leftover copy would keep
# shadowing the package.
if [ -f /usr/local/bin/pie ] && ! pacman -Qo /usr/local/bin/pie >/dev/null 2>&1; then
    echo "Removing the unpackaged /usr/local/bin/pie that shadows the AUR package"
    sudo rm /usr/local/bin/pie
fi

# The AUR pie depends on php-sodium, which ships /usr/lib/php/modules/sodium.so.
# The old phar built that same file itself (`pie install php/sodium`), and pacman
# refuses to overwrite an unowned file, so the pie build fails on a file conflict
# three times over and takes install-all.sh down with it.
SODIUM_SO=/usr/lib/php/modules/sodium.so
if [ -f "$SODIUM_SO" ] && ! pacman -Qo "$SODIUM_SO" >/dev/null 2>&1; then
    echo "Removing the PIE-built $SODIUM_SO so php-sodium can own it"
    sudo rm "$SODIUM_SO"
fi

echo "Installing PIE"
omarchy-pkg-aur-add pie

# php-sodium ships the module but no conf.d entry. On a machine that had the phar,
# PIE's own /etc/php/conf.d/80-sodium.ini already loads it, and a second
# `extension=sodium` makes PHP warn on every invocation, so only add one when
# nothing loads it yet.
if ! php -m 2>/dev/null | grep -Fxq sodium; then
    echo "Enabling sodium in /etc/php/conf.d/sodium.ini"
    echo "extension=sodium" | sudo tee /etc/php/conf.d/sodium.ini >/dev/null
fi

echo "PIE setup complete!"
