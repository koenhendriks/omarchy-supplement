#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/lib/omarchy-plugin.sh"

PACKAGED_WIDGET="/usr/share/omarchy/shell/plugins/bar/widgets/Tray.qml"

plugin_init "${USER:-$(id -un)}.tray"
plugin_require_packaged "$PACKAGED_WIDGET" || exit 1
plugin_require_shell || exit 1

if ! PATCHED_TRAY="$(python3 - "$PACKAGED_WIDGET" <<'PY'
import pathlib
import sys

source = pathlib.Path(sys.argv[1]).read_text()

changes = [
    (
        '  readonly property var pinnedItems: bucket("pinned")',
        '  readonly property bool autoPin: settings.autoPin === true\n'
        '  readonly property var pinnedItems: autoPin ? allItems : bucket("pinned")',
        1,
    ),
    (
        '  readonly property var drawerItems: bucket("drawer")',
        '  readonly property var drawerItems: autoPin ? [] : bucket("drawer")',
        1,
    ),
    (
        '  readonly property bool hasDrawer: allItems.length > 0 || sectionCount > 0 || barDragging',
        '  readonly property bool hasDrawer: (!autoPin && allItems.length > 0) || sectionCount > 0 || barDragging',
        1,
    ),
    (
        'if (button === Qt.LeftButton || button === Qt.RightButton) root.managePopupOpen = !root.managePopupOpen',
        'if (!root.autoPin && (button === Qt.LeftButton || button === Qt.RightButton)) root.managePopupOpen = !root.managePopupOpen',
        2,
    ),
    (
        '    open: root.managePopupOpen',
        '    open: !root.autoPin && root.managePopupOpen',
        1,
    ),
]

# Keep the built-in eligibility filters and drawer support for bar widgets.
for old, new, expected in changes:
    count = source.count(old)
    if count != expected:
        sys.exit(f"Expected {expected} matches for {old.strip()!r}, found {count}")
    source = source.replace(old, new)

print(source, end="")
PY
)"; then
    echo "Patching $PLUGIN_ID failed; the packaged tray's shape must have changed"
    exit 1
fi

echo "Rebuilding $PLUGIN_ID from $PACKAGED_WIDGET"
plugin_stage_previous

if ! omarchy plugin clone omarchy.tray >/dev/null; then
    echo "Cloning omarchy.tray failed"
    restore_previous
    exit 1
fi

if ! printf '%s\n' "$PATCHED_TRAY" >"$PLUGIN_DIR/Tray.qml"; then
    restore_previous
    exit 1
fi
unset PATCHED_TRAY

plugin_settle

echo "Omarchy tray setup complete!"
