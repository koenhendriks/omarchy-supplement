# omarchy-supplement

Personal additions on top of [Omarchy](https://omarchy.org): extra packages, a
few Hyprland and Quickshell overrides, and two work VPNs moved off NetworkManager.

Everything is driven by small `install-*.sh` scripts. They are idempotent 
and they write to `~/.config` and `/etc` rather than expecting you to
symlink this repo yourself.

## Quick start

    git clone <this repo> ~/omarchy-supplement
    cd ~/omarchy-supplement
    cp .env.example .env      # fill in the VPN credentials
    ./install-all.sh

`install-all.sh` sources each script in dependency order. Several steps use
`sudo` and will prompt.

A fresh clone cannot finish the VPN step on its own: `vpn/certs/` is gitignored
and has to be restored out of band first. See [Secrets](#secrets).

## Layout

Scripts are listed in the order `install-all.sh` runs them: strip the stock
install down first, then add packages, then layer config on top.

| Path | What it is |
| --- | --- |
| `install-all.sh` | Runs everything below, in order |
| `remove-webapps.sh` | Clears every Omarchy webapp |
| `remove-preinstalled.sh` | Drops preinstalled apps not wanted here (aether, monologue, obsidian, libreoffice, pinta, cliamp) |
| `install-bind.sh` | `bind`, for `dig` and friends |
| `install-nmap.sh` | nmap, for port and service scans |
| `install-nano.sh` | nano, which Omarchy does not ship |
| `install-ark.sh` | Ark, plus the 7z and rar handlers it treats as optional |
| `install-bitwarden.sh` | Bitwarden desktop and CLI |
| `install-1password.sh` | 1Password desktop and CLI |
| `install-phpstorm.sh` | PhpStorm and its bundled JRE |
| `install-datagrip.sh` | DataGrip and its bundled JRE |
| `install-sublime-text.sh` | Sublime Text 4 |
| `install-nextcloud.sh` | Nextcloud client, plus sync exclusions for agent scratch and lock files |
| `install-glab.sh` | GitLab CLI |
| `install-claude-sessions.sh` | [claude-sessions](https://github.com/koenhendriks/claude-sessions): fuzzy finder that lists and continues every Claude Code session |
| `install-claude-sudo.sh` | Lets Claude Code run `sudo` through a zenity password dialog that says why it is asking: installs `claude/bin/sudo-askpass`, sets `SUDO_ASKPASS` in `~/.claude/settings.json` and keeps a marked block in `~/.claude/CLAUDE.md` |
| `install-kanso.sh` | [Kanso](https://github.com/koenhendriks/kanso): terminal cockpit for Jira tickets, GitLab merge requests and Claude Code sessions, from the AUR (`kanso-tui-bin`) |
| `install-pastemill.sh` | [Pastemill](https://github.com/koenhendriks/pastemill): formats, encodes, decodes and hashes what you paste, from the tray or the terminal, plus the formatters it calls |
| `install-jira-cli.sh` | jira-cli, pointed at the work Jira with the `.env` token in `~/.netrc` |
| `install-sentry-cli.sh` | Sentry CLI |
| `install-slackcli.sh` | slackcli, for reading and sending Slack messages from the terminal |
| `install-teams.sh` | Teams for Linux |
| `install-vox.sh` | [Vox](https://github.com/koenhendriks/vox): noise removal, EQ and compression on the microphone, offered to every app as the Vox Microphone, with switchable profiles from the tray. Turns it on, now and at login |
| `install-outlook.sh` | Outlook as an Omarchy webapp |
| `install-yaak.sh` | Yaak, with a WebKitGTK workaround in its desktop entry |
| `install-wifiman.sh` | WifiMan Desktop, with the same WebKitGTK workaround |
| `install-opendeck.sh` | OpenDeck (Stream Deck), plus a udev reload the pacman hook misses |
| `install-vox-opendeck.sh` | Vox's OpenDeck plugin, for Stream Deck keys that switch Vox profiles, play the soundboard and turn effects on and off. If Vox lacks the `opendeck` command, setup skips the plugin. Upgrade Vox and rerun `./install-vox-opendeck.sh` |
| `install-logiops.sh` | logiops, plus a config turning the MX Master 3's thumb button into a workspace switch |
| `install-chrome-profiles.sh` | Per-profile Chrome launchers (`koen`, `yourhosting`) |
| `install-le-ca.sh` | Let's Encrypt roots into the system trust store |
| `install-openvpn.sh` | openvpn3, plus a fix to its profile storage |
| `install-strongswan.sh` | strongSwan, plus non-root `swanctl` access |
| `install-vpn.sh` | Imports both VPN profiles, rendering secrets from `.env` |
| `install-video-accel.sh` | `vainfo`, to see which VA-API driver resolved |
| `install-hyprland-overrides.sh` | Adds `dofile()` lines for `hypr/*.lua` |
| `install-omasnap.sh` | Installs `omasnap/omasnap.conf`: the screenshot editor opens as a window, so it lands on the focused monitor |
| `install-omarchy-bar.sh` | Rebuilds the `<user>.bar` plugin: a patched clone with `maxWidth` and drag-to-reorder turned off |
| `install-omarchy-notifications.sh` | Rebuilds the `<user>.notifications` plugin: top-centre toasts and a muted-app list |
| `install-omarchy-workspaces.sh` | Rebuilds the `<user>.workspaces` plugin so clicking the active workspace cycles through `custom_center` too, and puts the toggle on `PATH` |
| `install-omarchy-tray.sh` | Rebuilds the `<user>.tray` plugin, which pins arriving tray icons when `autoPin` is enabled in the bar layout |
| `install-omarchy-calculator-plugin.sh` | Adds the menu calculator plugin, which stands in for the built-in `omarchy.menu` |
| `install-omarchy-spotify-plugin.sh` | Adds the Omarchy Spotify plugin and installs its playback backend up front |
| `install-omarchy-shell.sh` | Merges `omarchy/shell-bar.json` into the Quickshell bar layout, installs the bar's command scripts, and puts the VPN toggle on `PATH` as `vpn` |
| `install-omarchy-jira-plugin.sh` | Adds the menu Jira plugin, points it at the work Jira and hands it the API token from `.env` |
| `enable-sshd.sh` | Omarchy's sshd setup with the GitHub keys of `koenhendriks`: key-only logins, rate-limited port 22 |
| `lib/omarchy-plugin.sh` | Shared clone/patch/restart helpers for the plugin installers |
| `hypr/` | Hyprland override modules in Lua (bindings, monitors, windows, input, looknfeel, custom layout) |
| `omarchy/` | Quickshell bar layout fragment, plus the scripts its command modules run |
| `claude/` | The askpass dialog and the CLAUDE.md block `install-claude-sudo.sh` installs |
| `vpn/` | VPN profiles and certificates -> see [vpn/README.md](vpn/README.md) |

## Config overrides

**Hyprland** keeps its own config; the installer only appends a `dofile()` line
per file in `hypr/` to `~/.config/hypr/hyprland.lua`, so those modules stay
authoritative and Omarchy's defaults are never edited. They load last, after
Omarchy's defaults and after `~/.config/hypr/*.lua`, so they win.

`hypr/monitors.lua` is the one override that differs per machine: it branches on
whether an `eDP-1` connector is present, giving the XPS 15's screens plain
dwindle, and the desktop its ultrawide + Dell arrangement with `custom_center`
on the ultrawide. The branch is not cosmetic -- a workspace rule applies
wherever the workspace lands, so without it the ultrawide's layout also lands on
the laptop's panel. Since Omarchy 4.5 each monitor owns a block of ten global
workspace numbers, so the file reads a monitor's block from
`~/.local/state/omarchy/monitor-workspaces` and pins all ten of its workspaces
rather than assuming 1-10. See the notes below.

Omarchy 4 (quattro) moved Hyprland from `.conf` to Lua. The overrides here use
Omarchy's own helpers — `o.bind` for keys, `o.window` for window rules — rather
than raw `hl.*` calls, so they keep the descriptions that
`omarchy menu keybindings --print` renders and pick up whatever `o.bind` learns
to do next. Input is the exception: `follow_mouse`, the plain Caps Lock and the
three- and four-finger workspace swipes in `hypr/input.lua` have no `o.*`
wrapper, so they go through `hl.config` and `hl.gesture` directly.

**The bar** is Quickshell now, not waybar: Omarchy 4 (quattro) replaced waybar
with `omarchy-shell`, and most of what used to be a custom waybar module is a
first-party widget. `omarchy/shell-bar.json` holds the wanted bar layout, and
`install-omarchy-shell.sh` merges it into the `bar` key of
`~/.config/omarchy/shell.json`, leaving `idle`, `plugins`, and `version` alone.

The mapping from the old waybar config:

| waybar | Quickshell |
| --- | --- |
| `custom/omarchy`, `hyprland/workspaces` | `omarchy.menu`, `omarchy.workspaces` |
| `mpris` | `omarchy.media` |
| `hyprland/window` | `omarchy.active-window` |
| `custom/weather`, `custom/update` | `omarchy.weather`, `omarchy.system-update` |
| `custom/voxtype`, `custom/screenrecording-indicator`, `custom/idle-indicator`, `custom/notification-silencing-indicator` | `omarchy.indicators` (Dictation, ScreenRecording, StayAwake, Dnd) |
| `custom/claudebar` | `omarchy.agents` |
| `tray`, `bluetooth`, `network`, `pulseaudio` | `<user>.tray`, `omarchy.bluetooth`, `omarchy.network`, `omarchy.audio` |
| `battery`, `clock` | `omarchy.power`, `omarchy.clock` |
| `cpu` (a btop launcher) | `cpu`, a custom command module reading out CPU temperature and load |
| `custom/vpn-mass`, `custom/vpn-sand` | `vpn-mass`, `vpn-sand`, custom command modules running `omarchy/bar/vpn` |

The VPN script is `omarchy/bar/vpn`, which
`install-omarchy-shell.sh` copies to `~/.config/omarchy/bar/scripts/` where
`shell.json` points at it. A **single click toggles** the tunnel — `vpn toggle
<name>` connects when it is down and disconnects when it is up — rather than
waybar's left-to-connect / right-to-disconnect split.

The same installer drops a second copy at `~/.local/bin/vpn`, so anything other
than the bar can drive the tunnels — a Stream Deck key, a Hyprland binding, a
script:

    vpn toggle MassMarket
    vpn status Sandwave

Two copies rather than a symlink into `~/.config`, so a caller on `PATH` keeps
working when the bar's script directory is rebuilt or reset; both are written from
`omarchy/bar/vpn` on every installer run, so they cannot drift.

`status` and `toggle` are subcommands of one script deliberately: both have to
decide whether a VPN is up, and two copies of that check would eventually
disagree, giving a toggle that connects while the bar reads connected. A
standalone `~/.local/bin/vpn-toggle` used to hold the toggle half; its logic was
absorbed here and that script removed, so the bar has no dependency outside a
fresh clone of this repo — the `vpn` on `PATH` is the same file, not a second
implementation.

Its `class` is an array — `["connected", "active"]` — because `active` is the only
class the bar reacts to (`Bar.qml`: `klass.indexOf("active")`) and it is what
draws the widget lit, while the descriptive class stays readable for anything
else. The glyphs are `\u` escapes rather than literal characters, since agent
editing tools strip multi-byte codepoints in some positions.

`omarchy/bar/cpu` is installed the same way and replaces what used to be a bare
btop-launcher icon: it prints CPU temperature in celsius and load as a
percentage. The sensor is located by hwmon *name* (`k10temp` on AMD, `coretemp`
on Intel) rather than by path, because hwmon numbering is not stable across
boots, and the package label (`Tctl` / `Tdie` / `Package id 0`) is preferred over
the per-core inputs beside it. Load is a delta between runs, cached in
`XDG_RUNTIME_DIR`: `/proc/stat` counts jiffies since boot, so one read says
nothing about now, and caching means the figure covers the poll interval without
the script having to sleep.

**Clock on the right.** Before 4.5, `panels/clock/Panel.qml` hardcoded
`centerOnBar: true`, so a clock anywhere but the middle opened its calendar in
the centre of the screen, and this repo carried a `<user>.clock` clone to make it
configurable. 4.5 ships both the clock and the weather panel with
`centerOnBar: false`, which opens each under its own icon, so the clone was
dropped and the layout uses `omarchy.clock` again.

**Centre of the bar.** 4.5 splits the centre into `centerBegin`, `center` and
`centerEnd`: `center` is the centred group and the other two hang off its edges.
That replaces the old `centerAnchor` key, which 4.5 no longer reads. The active
window title is the whole of `center`, with the indicators before it and weather,
updates and the keyboard layout after it, so the title stays in the middle of the
bar however wide the indicators are.

Cloning a bar widget rewrites the layout entry's id in place
(`omarchy.workspaces` becomes `<user>.workspaces`) and keeps the entry's own
settings. Because that id is per-user, the fragment spells it `@user@.workspaces` and
`install-omarchy-shell.sh` substitutes the placeholder when merging, so the
checked-in layout carries no particular username.

**Bar width on the ultrawide.** waybar had `"width": 2560`, so on the 5120px AOC
the bar covered the middle half. Quickshell has no width setting — the bar
anchors left+right and fills the monitor — so `install-omarchy-bar.sh` clones the
built-in bar into `~/.config/omarchy/plugins/<user>.bar` and adds one: a
`maxWidth` property, set to 2560 via `bar.maxWidth` in `shell.json` (from
`omarchy/shell-bar.json`). That centres the bar on DP-1 and leaves the 2560px
Dell untouched.

What it narrows is the bar's **strip**, not its window. Since 4.5 the stock
bar's window already spans the whole screen, draws only a strip along its edge
and masks pointer input to that strip, so the patch narrows and centres the strip
and the uncovered edges stay clickable. Insetting the window with margins is the
obvious implementation and it breaks every panel: see the note below.

The clone also turns off drag-to-reorder (`canReorder` is `false`). Dragging a
widget off the bar removes it from `shell.json`, and a stray drag is how the tray
once went missing. The layout now changes only through `shell.json`,
`omarchy bar` or `omarchy/shell-bar.json`.

The clone is **derived, never hand-edited**: every run rebuilds it from the
packaged bar and re-applies the patches, so an `omarchy update` that improves the
bar is picked up instead of frozen at the day it was cloned. Re-run
`install-omarchy-bar.sh` after each `omarchy update`. If Omarchy reshapes the
code the patches anchor to, the script refuses to write and restores the previous
clone rather than leaving a broken bar.

**Centre master in the layout cycle.** Clicking the active workspace in the bar
(and `SUPER + ALT + L`) cycles its layout, and the stock
`omarchy-hyprland-workspace-layout-toggle` only knows dwindle, floating and
scrolling. `install-omarchy-workspaces.sh` clones the workspaces widget, points
its click at `omarchy/bin/omarchy-supplement-workspace-layout-toggle` and gives
`custom_center` a columns glyph. That toggle cycles `custom_center`, dwindle,
floating and scrolling on the workspaces `hypr/monitors.lua` lists in
`~/.local/state/omarchy-supplement/custom-center-workspaces`, and hands every
other workspace to the stock one.

Three plugins are cloned this way (bar, workspaces and notifications), and the
mechanics they share live in `lib/omarchy-plugin.sh`: staging the old copy outside
the watched plugins directory, waiting for the shell's IPC before cloning,
rolling back a failed patch, and the pid-checked restart. Each installer is then
just its guards, its `omarchy plugin clone` call, and its own patch. Two bugs in
that block had to be fixed three times before it was shared, which is the reason
it is shared.

**Notifications** come from two pieces that have to be installed together.

`install-omarchy-notifications.sh` rebuilds `<user>.notifications`, a clone of the
first-party service, with two patches. The first moves toasts from the top-right
corner, where `Service.qml` hardcodes them, to the top centre. The second adds a
`mutedApps` list, because the shell has no per-app mute at all — `notifications.json`
holds a single `dnd` boolean and nothing else. A muted app is routed down the
existing DND branch: no toast, but still a history entry, so it can still be
scrolled back through. The list is `MUTED_APPS` at the top of the installer,
matched case-insensitively against the freedesktop `app_name`.

`Nextcloud` is on it. Its desktop client re-announces every sync failure and has
no setting that stops it: every notification toggle in `nextcloud.cfg` is already
off and the `Sync Activity` error toasts still arrive, while the same message is
already sitting in the client's own activity list.

That mute is the symptom half. The cause half is in `install-nextcloud.sh`, which
appends sync exclusions for the files that fail: `$HOME` itself is the sync root
(account 0 syncs `/home/koen` to `/omarchy`), so agent scratch directories and
lock files are created and deleted again inside a single sync run, and the client
reports each one as an error. The patterns are appended line by line, guarded by
`grep -Fxq`, because the file also carries hand-added entries and the client loads
`/etc/Nextcloud/sync-exclude.lst` alongside it — this file is a supplement to the
shipped list, not a replacement for it, and does not need a copy of its contents.
Excluding a path stops the client updating what is already on the server; it does
not delete it. The client has to be restarted to pick the patterns up.

History is Omarchy's own, on SUPER + SHIFT + ALT + comma. The third-party
`shavanced.notification-center` bar widget that used to provide it was dropped
when notifications 2.0.0 (Omarchy 4.5.0) removed nearly every service property it
bound to (`popupModel`, `historyDir`, `clearHistory`, ...), leaving it with
unresolved colours and an empty list.

**The menu** is the built-in one with arithmetic added.
[koenhendriks/omarchy-menu-calculator-plugin](https://github.com/koenhendriks/omarchy-menu-calculator-plugin)
is installed by `install-omarchy-calculator-plugin.sh` and declares
`clonedFrom: omarchy.menu`, so enabling it disables the built-in menu and takes
over every route into it — the `SUPER` keybind, `omarchy menu`, and any script
that summons `omarchy.menu` — without a keybinding changing anywhere. Typing an
expression into the search field puts the answer on top as a real menu row;
`Enter` copies it. Anything that is not arithmetic leaves the results alone.

It is *not* a derived clone: nothing here rebuilds or patches it, so the
installer adds it once and pulls its upstream on every run after that, through
`plugin_add_or_update()`. That pull is the point rather than a nicety: the
appLibrary entry below is what a plugin sitting weeks behind a release it already
had looks like. Beyond adding it the installer checks that it is
*enabled*, because an installed-but-disabled clone leaves the stock menu in place
while `omarchy plugin list` still shows the plugin.

Because it is also a bar widget, the layout fragment names it rather than
`omarchy.menu` for the Omarchy button — see below.

**Jira tickets open from the menu** through
[koenhendriks/omarchy-menu-jira-plugin](https://github.com/koenhendriks/omarchy-menu-jira-plugin),
installed by `install-omarchy-jira-plugin.sh`. Typing an issue key such as
`SWD-16967` puts one row on top that opens `<baseUrl>/browse/SWD-16967` in the
default browser; anything that is not an issue key leaves the results alone.
That plugin is a `service` rather than a second clone of the menu, because only
one clone can *be* the menu (see below), and a clone would have displaced the
calculator. Its settings live on its own entry in `shell.json`, which the
installer writes and the shell rereads on save.

Those settings include an Atlassian API token, which is what turns the row from
a URL builder into something that knows about the Jira on the other end: the
projects the account can see become the filter, cached for a day under
`~/.cache/omarchy-menu-jira/`, and the ticket's title becomes the row's second
line. Hence `projects` being empty in the installer rather than listing `SWD`:
34 projects fetched from Jira is a better list than one maintained here. The
token comes out of `.env` (see [Secrets](#secrets)); with no token in there the
plugin still opens tickets and simply asks Jira nothing.

**Idle** is no longer overridden here. Omarchy 4 (quattro) removed hypridle
entirely; idle timings now live in `~/.config/omarchy/shell.json` under `idle`,
and stay at Omarchy's defaults.

## VPNs

Two connections, two protocols, two clients. Both replaced NetworkManager
profiles, and neither is reachable through `nmcli` any more.

| | MassMarket | Sandwave |
| --- | --- | --- |
| Protocol | OpenVPN | IKEv2/IPsec |
| Client | openvpn3 | strongSwan |
| Up | `openvpn3 session-start --config MassMarket` | `swanctl --initiate --child Sandwave` |
| Down | `openvpn3 session-manage --config MassMarket --disconnect` | `swanctl --terminate --ike Sandwave` |
| Status | `openvpn3 sessions-list` | `swanctl --list-sas` |

Waybar shows both as `MM` and `SW` indicators: left click connects, right click
disconnects. [vpn/README.md](vpn/README.md) covers the conversion details.

## Secrets

`.env` holds the VPN credentials and the Jira API token, and is gitignored;
`.env.example` documents the variables. `install-vpn.sh` reads it and renders
the credential files each client needs, `install-omarchy-jira-plugin.sh` copies
`JIRA_API_TOKEN` into the plugin's entry in `shell.json`, and
`install-jira-cli.sh` writes it to `~/.netrc` as the password for the Jira host.
Nothing secret is committed. The Jira token is the one optional entry: without it
that plugin still opens tickets, it just stops looking anything up, and jira-cli
cannot be configured at all.

Also gitignored, and required at install time but never committed:
`vpn/certs/` (the OpenVPN client certificate and private key) and the original
`vpn/*.nmconnection` files, which contain passwords in plaintext.

## Things that cost time to work out

Non-obvious behaviour this repo works around. Each has a comment at the relevant
line, collected here so it is findable.

- **`omarchy-pkg-add` is pacman, and Omarchy ships a repo of its own.** The
  helper every installer here now calls runs `pacman -S`, not `yay`, so it fails
  on an AUR-only name and `omarchy-pkg-aur-add` is the one that takes those. What
  makes the split worth checking rather than guessing is the `[omarchy]` repo:
  `1password`, `1password-cli` and `sublime-text-4` all live there, so three
  packages that look like obvious AUR builds are plain `pacman` installs. `pacman
  -Si <pkg>` settles it. Packages also move between the two: OpenDeck started
  as the AUR's `opendeck-bin`, which was removed once Arch packaged it in
  `extra` as `opendeck`.
- **Neither helper upgrades anything.** Both open with `omarchy-pkg-missing` and
  do nothing at all when every named package is present, where `yay -S --needed`
  would still pull a newer version. That is the right division of labour, since
  `omarchy update` upgrades the system, but it means an installer can no longer
  be used to force a package forward. `install-openvpn.sh` is where that bites:
  its soname rebuild stays on raw `yay -S --rebuild`, because no Omarchy helper
  expresses `--rebuild` and `omarchy-pkg-aur-add` would skip the package anyway,
  the installed-but-broken case being exactly the one it refuses.
- **Omarchy's own installer for an app can do more than install it.** `omarchy
  install service 1password` is the only entry in Omarchy's catalog covering
  anything this repo installs, and beyond `omarchy-pkg-add 1password
  1password-cli` it registers the 1Password extension in
  `/usr/share/chromium/extensions` and launches the app. `install-1password.sh`
  calls the helper rather than the service installer for both reasons: a GUI
  opening in the middle of `install-all.sh` is not wanted, and the extension step
  targets Chromium while Google Chrome is Omarchy's default browser since 4.6,
  which reads a different directory. The packages are identical either way.
- **openvpn3 stores a *snapshot* of a profile.** Certificates and credential
  files are inlined at import time. Editing `vpn/MassMarket.ovpn` does nothing
  until `install-vpn.sh` re-imports it, and `vpn/certs/` must stay where it is.
- **openvpn3's `--persistent` silently fails out of the box.** Its config
  manager runs as the `openvpn` user, but the package ships
  `/var/lib/openvpn3/configs` as `root:root`, so profiles vanish when the service
  idles out or the machine reboots. `install-openvpn.sh` fixes the ownership.
- **A repo update can break an AUR package without pacman noticing.** `jsoncpp`
  1.9.8 replaced `libjsoncpp.so.26` with `.27`, and `openvpn3` — built from the
  AUR against the old soname — stopped starting at all: `error while loading
  shared libraries`. Nothing in the package database says so, because the
  recorded dependency is `jsoncpp>=0.10.5` and that is still satisfied, so
  `omarchy-pkg-aur-add openvpn3` finds the package installed and skips it on
  every re-run. The break shows up two scripts later, as a linker error out of
  `install-vpn.sh`'s first `config-import`. `ldd` on the binary is the only place
  it is visible; `install-openvpn.sh` looks there and rebuilds the package, and
  `install-vpn.sh` runs `openvpn3 version` rather than trusting `command -v`.
- **Compression has to be a profile override, not a directive.** The MassMarket
  server pushes compression; openvpn3 rejects it by default and tears the session
  down one line after connecting. `allow-compression` inside the `.ovpn` is
  parsed and then ignored, only `config-manage --allow-compression asym` works.
- **`serviceFor()` is an exact-id lookup, so a cloned service is invisible to
  anything that asks for the original by name.** Cloning a plugin with a
  non-widget kind adds the source to `disabledPlugins`, which is what keeps a
  single notification daemon on the bus — but `shell.qml`'s `serviceFor()` does no
  `clonedFrom` resolution, so `firstPartyServiceFor("omarchy.notifications")`
  returns null for as long as `<user>.notifications` is the live implementation.
  A widget bound to it renders empty, with nothing in the journal to say why,
  because a null there is a perfectly legal binding result.
  `PluginRegistry.resolveEnabledId()` is the resolution `serviceFor()` lacks: it
  maps a built-in id onto whichever enabled plugin declares `clonedFrom` it and
  returns the id unchanged when none does.
  Anything else that looks a first-party service up by name has the same hole.
- **A bar layout entry naming a cloned widget renders an empty slot, silently.**
  `serviceFor()`'s hole above has a twin on the bar. `shell.qml`'s
  `syncPluginWidgets()` registers each *enabled* widget under its own
  `manifest.id` and drops the registration of anything disabled, and the bar's
  `ModuleSlot` looks the layout entry's id up in that registry verbatim — no
  `clonedFrom` resolution on this path either. So once the calculator plugin
  disables `omarchy.menu`, an entry still saying `omarchy.menu` matches nothing,
  falls through to the empty module, and the Omarchy button simply is not there:
  no warning, no gap, nothing in the log. `omarchy/shell-bar.json` names
  `io.github.koenhendriks.menu-calculator` for that reason. `omarchy plugin
  enable` does rewrite the live `shell.json` entry in place, which is why the
  button reappears by itself — but it reinserts it *after* `omarchy.workspaces`
  rather than where it was, so `install-omarchy-calculator-plugin.sh` runs before
  `install-omarchy-shell.sh` and the layout merge puts it back at the front.
- **Anything the bar stores by being clicked is reverted by the next installer
  run.** `install-omarchy-shell.sh` merges `omarchy/shell-bar.json` with
  `config["bar"].update(fragment)`, which is per *top-level key*, and `layout` is
  one of them. So the whole layout is replaced wholesale: widget order, and every
  widget the fragment does not name. Per-widget settings living on a layout entry
  used to go with it. The merge now starts each entry from the live entry of
  the same id and applies the fragment's settings on top. The tray layout
  enables `autoPin`, which shows every eligible tray icon on the bar as soon
  as it registers. Right-clicking the clock walks `CLOCK_FORMATS` and writes the chosen format
  back to its `shell.json` entry, so a format picked by clicking survives
  restarts and then quietly goes back to the fragment's on the next
  `./install-all.sh`. It reads as the installer having no opinion about the clock
  when in fact it has the only one that lasts. The fix is to put the wanted value
  in the fragment: `format` is `ddd d MMM HH:mm` there because that is the preset
  the bar should come up with, four right-clicks along the ring from the stock
  `dddd HH:mm`.
- **Only one plugin can *be* the menu, and only a service can add rows to
  whichever one that is.** `resolveEnabledId()` walks `installedPlugins` and
  returns the first enabled plugin declaring `clonedFrom: omarchy.menu`, so two
  clones that each add a search row do not compose: one of them wins, and which
  one is decided by map iteration order rather than by anything a user set. A
  `service` plugin composes instead. It is handed `shell`, and
  `shell.panelLoaders[resolveEnabledId("omarchy.menu")].item` is the live menu
  whichever plugin is providing it, whose `items` and `itemOrder` accept an
  injected row exactly the way the menu's own providers hand theirs over. That is
  what lets the Jira plugin sit alongside the calculator clone instead of
  replacing it. The catch is reloading: `_syncServices()` mounts a service once
  and skips any id already in `_services`, so saving a service's QML reloads
  nothing, and neither does `omarchy-shell shell rescanPlugins`. A code change
  needs `omarchy restart shell` while a *settings* change, read off `shellConfig`,
  is live on save, which makes an edit that does nothing look like a broken
  plugin rather than a stale one.
- **A cloned menu is handed a `shell` with no `appLibrary`, and loses every
  application without a word.** The same class of hole as the two above, one
  layer down: `shell.qml` builds a capability-scoped `PluginShellApi` for a
  third-party plugin, and in Omarchy 4.0.3 `appLibrary` comes out null on it even
  though the manifest declares the `menu` kind that is supposed to earn it. The
  stock menu never sees this, because `pluginShellFor()` returns the `ShellRoot`
  itself to a first-party plugin. `Menu.qml`'s `mergeAppRows()` opens with
  `if (!root.appLibrary) return`, so the calculator clone had no applications at
  all: an Apps submenu reading "Nothing here yet", no app in search, and nothing
  in the journal — a null there is a legal binding result, same as the
  `serviceFor()` hole. It presents as something else entirely, because the first
  thing anyone searches for is a specific app: the Chrome profile launchers
  `install-chrome-profiles.sh` writes look broken when the launchers are fine and
  `DesktopEntries` parses both. `ldd`'s equivalent here is asking the plugin
  itself — logging `root.shell` and `root.appLibrary` from inside the clone is the
  only place the null is visible. Fixed in the calculator plugin (v1.1.0), which
  now rebuilds the capability from `DesktopEntries` plus the shell's own
  `AppSearch.js` and `hidden-entries.sh`, and stands aside if a host ever
  provides one.

  The sequel is that a fix in a plugin repo is not a fix on the machine.
  `omarchy update` does not pull third-party plugins and `omarchy plugin add`
  refuses an id it already has, so the installers used to skip an installed
  plugin outright and v1.1.0 sat unpulled for weeks while the menu went on
  showing no applications. That is indistinguishable from the original bug, and
  looks for all the world like `omarchy update` reintroducing it. The two installers
  whose upstream is ours now call `plugin_add_or_update()`, which updates instead
  of skipping and restarts the shell when the commit actually moved. The spotify
  installer still only adds: pulling a third party's main on every run is
  unreviewed code landing in the shell.
- **A stale `<user>.notifications` swallows notification buttons.** The clone is
  rebuilt only when `install-omarchy-notifications.sh` runs; `omarchy update`
  replaces the packaged plugin but leaves the clone alone. Omarchy 4.5.0 shipped
  notifications 2.0.0, which draws `omarchy-notification-send --action` buttons,
  and switched screenshots to omasnap, whose toast offers Open and Edit. The 1.0.0
  clone drew neither button, and a card click runs the *first* action, so
  clicking a screenshot toast opened imv instead of the editor. After an Omarchy
  update that touches `shell/plugins/notifications`, re-run the installer; a
  patch that no longer matches fails loudly and leaves the previous clone in place.
- **`omarchy remove preinstalls` takes the AI CLIs with it.** Besides web apps,
  TUIs and a dozen packages, it runs `omarchy-mise-default-tools disable`, which
  makes mise ignore `/etc/mise/conf.d/omarchy-tools.toml`. That file is where
  claude, codex, opencode, gh, node and uv come from on this machine; the user's
  own mise config declares only go. So `remove-preinstalled.sh` keeps its own
  package list rather than calling the native command.
- **There is no per-app mute anywhere in the shell.** The quiet state is a
  single `dnd` boolean and that is the whole of it; the only per-app list in
  `Delivery.js` is `isEphemeral()`, hardcoded to `notify-send` and
  `omarchy-action`, and it decides recording, not display. Muting one noisy app
  means patching the service, which means cloning it — hence the hole above.
- **`omarchy plugin add --enable` puts a bar widget on the bar itself, and the
  layout merge then takes it away again.** A widget plugin's `manifest.json`
  declares a `defaultSection`, and adding it rewrites the live `shell.json` to
  insert the widget there, so it appears on the bar the moment it is installed —
  which is exactly what makes the loss hard to spot. `install-omarchy-shell.sh`
  merges `omarchy/shell-bar.json` over the `bar` key, and `layout` is one value:
  the fragment's three sections replace the live ones wholesale, dropping every
  entry the fragment does not name. So the widget is on the bar right after
  `install-omarchy-spotify-plugin.sh` and gone again one script later, with
  nothing logged and the plugin still enabled in `plugin list`. Any newly added
  widget needs its id in the fragment; `quickshell.spotify` is there for this
  reason.
- **The Spotify plugin's `scripts/setup.sh` resets the Connect device name.** It
  is the script the mini-player's "Set up and continue" button runs, and it pipes
  a device name — defaulting to `Omarchy Spotify` — through
  `scripts/configure-spotifyd.sh`, which rewrites `device_name` in
  `~/.config/omarchy-spotify/spotifyd.conf`. Re-running it therefore undoes a
  rename made in the widget's own settings, so
  `install-omarchy-spotify-plugin.sh` runs it only when the backend binary or its
  user unit is missing rather than on every pass. It also exits **30**, not 1,
  when no playback backend can be built for the architecture; that one is a
  warning here rather than a failure, because Spotify Connect control of other
  devices still works without a local backend.
- **`omarchy plugin add` exits non-zero on a plugin it already has.** It fails
  with "plugin '<id>' is already installed; update it with: omarchy plugin
  update". The installers here are *sourced*, so an unguarded `omarchy plugin
  add` aborts the entire `install-all.sh` run on its second pass — and it aborts
  at the plugin step, so everything after it is skipped too. Both third-party
  plugin installers check for the directory first.
- **The notification "centre" is a toast replay, not a panel.**
  `omarchy-shell notifications showHistory` re-shows past notifications through
  the normal toast column (`Service.qml`'s `showRecentHistory`), so history appears
  wherever toasts appear — top-right by default — and not anchored to whatever widget
  opened it. Nothing to reposition per-widget; moving history means moving toasts.
- **A Lua-registered layout is selected as `lua:<name>`, not `<name>`.**
  `hl.layout.register("custom_center", ...)` registers fine, and a workspace rule
  or `general:layout` set to the bare `custom_center` is accepted without a word
  of complaint — `hyprctl getoption general:layout` even reports it back. It just
  silently falls through to the default layout: `recalculate` is never called and
  windows keep their dwindle geometry, which reads as "my layout code is broken"
  rather than "the name never resolved". `hyprctl configerrors` stays clean and
  the Hyprland log says nothing. The prefix is the whole fix, so
  `hypr/monitors.lua` pins `lua:custom_center`. Load order does *not* matter — the
  registry is consulted when laying out, so `custom-layout.lua` may be sourced
  after the `monitors.lua` that references it.
- **`o.bind` takes the description second.** `o.bind(keys, description,
  dispatcher)`. Passing a dispatcher as the second argument leaves the real one
  `nil` and Hyprland rejects the bind with `hl.bind: dispatcher must be a
  dispatcher (e.g. hl.dsp.window.close()) or a lua function` — one error per call,
  and the binding simply does not exist afterwards. The description is not
  optional decoration: it is what `omarchy menu keybindings --print` and SUPER + K
  list.
- **`hyprctl keyword` is dead under the Lua parser.** It answers `keyword can't
  work with non-legacy parsers. Use eval.` — `hyprctl eval 'hl.config({...})'`
  replaces it. Note eval applies the value without re-selecting a layout, so a
  layout change needs `hyprctl reload` to take effect.
- **A bar with no background is `bar.background`, not a broken patch.** The bar
  paints its background unless `bar.background` is `none` (or `glassy`, which
  shows what is behind it), and that is easy to set by accident with
  `omarchy bar background cycle`. It looks exactly like the width-capping patch
  having gone wrong, so check it first: `omarchy bar background opaque` puts it
  back. `omarchy/shell-bar.json` pins it to `opaque`, so `install-omarchy-shell.sh`
  undoes a stray change, and a bar made clear on purpose goes opaque again on the
  next install. Before 4.5 the key was `bar.transparent`; 4.5 reads `background`
  first and `omarchy bar background` deletes `transparent`, so a pin on the old
  key no longer holds, and the merge drops it.
- **Narrowing the bar *window* silently misplaces every panel.** Insetting the
  bar's left/right layer-shell margins to centre a narrower bar looks perfect
  until a panel is opened: `shell/Ui/PopupCard.qml` anchors popups to the bar
  window and maps the widget's position into that window's coordinate space, so
  each panel lands exactly `inset` px to the left of its own icon. Measured with
  a 1280px inset: the bluetooth icon's underline at x=3712, its panel centred at
  x=2432. Panels that centre themselves on the bar (`centerOnBar`) hide the
  bug, because centring on a bar that is itself centred looks right either way,
  so test with bluetooth, network or agents. `PopupCard.qml` sits outside
  the bar plugin and so cannot be patched from the clone, which is why the width
  cap narrows the strip and leaves the window alone.
- **A broken bar plugin fails silently, and takes the fallback with it.**
  `shell.qml`'s `Loader.Error` handler reads `errorString`, which `Loader` does
  not have. The `ReferenceError` aborts the handler before
  `shell.failedBarId = shell.activeBarId`, so the fallback to the built-in bar
  never runs. That is why the symptom is "no bar" rather than an error message —
  worth knowing before debugging a bar that vanished. Recover with
  `omarchy bar use omarchy.bar && omarchy restart shell`.
- **`omarchy restart shell` reports failure on a perfectly good restart.** It
  kills the shell, relaunches it, then polls readiness for 20 × 0.1s — two
  seconds. The shell needs a shade longer than that here, so it prints "Omarchy
  shell did not become ready after restart." and exits non-zero while the shell
  comes up fine moments later. In a script that `install-all.sh` *sources*, that
  non-zero under `set -e` aborts the whole run, so the plugin installers call it
  with `|| true` and wait for the shell themselves. They check for a **new pid**
  rather than a successful `ping`: a shell that was never killed answers `ping`
  quite happily while still serving the previously compiled QML.
- **A spare copy left in `~/.config/omarchy/plugins/` gets loaded.** The shell
  scans that directory, so staging the old clone as `<id>.previous` beside the
  real one for rollback does not just log
  `Local plugin changed, reloading: <id>.previous` — the shell *instantiates* the
  staged `Bar.qml`, and the running bar can briefly come from the copy being held
  in reserve. Both installers therefore stage into
  `~/.cache/omarchy-supplement/` instead. Anything parked in the plugins dir is
  live, including backups.
- **`omarchy plugin clone` needs a shell that is answering.** It enables the clone
  over the shell's IPC socket, so run straight after a restart it fails with
  "omarchy-shell is not running". Both plugin installers wait for `shell ping`
  before cloning.
- **A QML change needs `omarchy restart shell`, not a hot reload.** Saving a file
  under `~/.config/omarchy/plugins/` logs `Local plugin changed, reloading` and
  the shell keeps serving the previously compiled QML, so an edit looks like it
  did nothing — the stale copy even reports errors against the *new* line
  numbers, which makes it look like the edit did not save. `shell.json` does
  hot-reload, but a changed bar layout comes back half-initialised: the active
  window title and the indicator toggles vanish and the journal only shows
  `Indicators.qml: Cannot read property 'bar' of null`. Adding or removing a
  plugin (`omarchy plugin remove`, `add`, `clone`) reloads the bar the same way,
  with the same result, so follow any of them with `omarchy restart shell`.
  `install-omarchy-shell.sh` restarts the shell whenever it writes the layout.
- **A Quickshell widget is "enabled" by being in the bar layout.** There is no
  separate on/off list: `omarchy plugin enable omarchy.media` just inserts
  `{"id": "omarchy.media"}` into `bar.layout` in `shell.json`, and
  `omarchy plugin list` reports anything absent from the layout as `disabled`.
  So writing the layout is all it takes — but a widget missing from the layout
  will not appear no matter what else is configured, which is why
  `omarchy.media` and `omarchy.active-window` needed adding rather than just
  moving. `omarchy.power` is the exception worth knowing: it is in the layout
  and still draws nothing on a desktop, because it hides itself without a
  battery.
- **A custom bar module needs no `exec`.** The command module renders
  `settings.text` when the command produces no output, and its timer only runs
  when `exec` is non-empty — so a static icon with an `onClick` is a valid module
  with no polling at all. Nothing here uses that shape any more (`cpu` polls now),
  but it is the cheap way to add a launcher button.
- **Command modules with an `exec` add a burst of QML noise on every layout
  rebuild.** Each rebuild logs ~112 `QQmlVMEMetaObject: Internal error -
  attempted to evaluate a function in an invalid context` lines, immediately after
  the `moduleName` TypeError below and from the same broken injection: the poll's
  `onStreamFinished` fires against an instance the rebuild is tearing down.
  Measured A/B — 112 with the two VPN modules present, 0 without. It is a
  one-off per rebuild, not per poll (two 20s steady-state windows: zero), and the
  widgets read correct state throughout. Noise, not breakage.
- **Command modules log a harmless `moduleName` TypeError.** The bar's
  `injectProps()` in `Bar.qml` assigns `bar`, `moduleName`, and `settings` into
  every custom module, but the built-in `CustomCommandModule` declares
  `moduleName` and `settings` as `readonly` and derives both from its own
  `entry`. The assignment throws, which also skips the `settings` line after
  it — and neither matters, because the component already has correct values.
  Expect one `WARN ... Cannot assign to read-only property "moduleName"` per
  module per monitor in `journalctl --user`.
- **`omarchy.media` and `omarchy.active-window` show the same text while
  browser media plays.** Not a duplicated widget: the MPRIS track and the
  focused window title genuinely match when the focused window is the one
  playing. Worth remembering before "fixing" it.
- **`omarchy-refresh-config` writes through a symlink.** It installs defaults with
  `cp -f`, which follows the destination symlink, so pointing a file under
  `~/.config` at a copy in this repo would have an `omarchy refresh` overwrite the
  repo copy rather than the one in `~/.config`. Any config that has an
  `omarchy refresh` for it must be installed as a plain file, not symlinked —
  which is why `install-omarchy-shell.sh` copies `omarchy/bar/vpn` into place
  instead of linking it.
- **Before Omarchy 4.5, video decode went to the NVIDIA GPU on a hybrid laptop,
  and Chrome tore itself apart over it.** `default/hypr/nvidia.lua` used to set
  `LIBVA_DRIVER_NAME=nvidia` whenever an NVIDIA GPU with GSP firmware was present,
  without asking whether it drove a display. On this XPS the panel hangs off the
  Intel iGPU and the RTX 3050 Ti has no DRM connectors at all, so Chrome rendered
  on Intel and decoded on NVIDIA, and every frame had to cross GPUs as a dmabuf
  import. Those imports fail intermittently, which presents as a broken *player*
  rather than a broken driver: video flickering, video black while the audio
  plays on, a window resize that fixes it for a while, and eventually a dead GPU
  process (`GPU process isn't usable. Goodbye.`). This repo carried a
  `hypr/graphics.lua` override for it. 4.5 fixed it upstream: `nvidia.lua` now
  sets the NVIDIA VA-API driver only when `omarchy-hw-nvidia-display` says NVIDIA
  holds `boot_vga`, so the override was dropped. If the symptoms come back, the
  one place the cause is visible is which driver the GPU process has mapped:
  `grep -o '/usr/lib/dri/.*_drv_video.so' /proc/<gpu-pid>/maps` answers
  `nvidia_drv_video.so` when decode is on the wrong GPU and `iHD_drv_video.so`
  when it is right.
- **Hyprland's `hl.env` reaches Chrome through an `import-environment` that only
  runs at login.** `default/hypr/autostart.lua` runs `systemctl --user
  import-environment $(env | cut -d'=' -f 1)` as an exec-once, which is how the
  compositor's env lands in the systemd user manager that `uwsm-app` launches
  apps from. Exec-once does not re-run on `hyprctl reload`, so an `hl.env` change
  is live for the config yet invisible to every app until the next login, and
  `systemctl --user set-environment` is what makes it testable now. Watch the
  ordering when setting one by hand: `dbus-update-activation-environment
  --systemd VAR` reads `VAR` out of the *calling shell*, so running it after
  `set-environment` from a shell that inherited the old value quietly puts the
  old value back.
- **`hypr/*.lua` is globbed into `hyprland.lua`.** `install-hyprland-overrides.sh`
  appends a `dofile()` line for every `.lua` in `hypr/`, so config for a *different*
  hypr daemon cannot be parked there — it all reaches Hyprland itself.
- **`dofile()`, not `require()`, for the Hyprland Lua overrides.** Two reasons.
  `package.path` covers `~/.config/?.lua` and `$OMARCHY_PATH`, not this repo, so
  `require` cannot find these files without editing the path first. And
  `default/hypr/bootstrap.lua` only clears `package.loaded` for the `hypr.`,
  `default.hypr.` and `omarchy.current.theme.` prefixes — a module required under
  any other name would be served from cache and quietly ignore every edit until
  Hyprland restarts. `dofile` re-reads the file on each `hyprctl reload`.
- **Trackpad gestures are `hl.gesture`, not a `gestures:` option.** The old
  `gestures:workspace_swipe = true` switch is gone — `hyprctl getoption
  gestures:workspace_swipe` answers `no such option`, which reads like the
  feature was dropped rather than moved. Since 0.55 each gesture is declared
  individually (`hl.gesture({ fingers = 3, direction = "horizontal", action =
  "workspace" })`) and the surviving `gestures:workspace_swipe_*` options only
  tune how the declared swipe behaves. One consequence of per-gesture
  declaration: a swipe on a different finger count is a separate registration,
  so covering both three and four fingers means two `hl.gesture` calls. Anything
  written for a pre-0.55 config, including most search results, is wrong here.
- **Rebinding a media key means re-stating its options.** `hl.unbind` +
  `o.bind` drops whatever `{ locked = true, repeating = true }` the Omarchy
  default carried. Without `locked` the volume keys go dead on the lock screen,
  and without `repeating` they fire once when held.
- **`hyprctl configerrors` really does validate the Lua config.** It reports
  unknown window-rule fields by name (`hl.window_rule: unknown field '...'`),
  so a clean run after `hyprctl reload` is a genuine check that every rule name
  survived the conversion, not just that the file parsed.
- **`hyprctl workspacerules` does not print `layout`.** It shows `monitor` and
  `default` and stops, so a per-workspace `layout = "master"` looks unset even
  when it is working. The layout a workspace actually ended up with is in
  `hyprctl workspaces -j` as `tiledLayout` — the direct answer, and it reports
  `dwindle` for a workspace whose rule never resolved just as plainly as for one
  that asked for dwindle, which is what makes the `lua:` prefix trap above
  survivable. Window geometry is the fallback: under the desktop config the
  master window on DP-1 is ~2536px wide and centered, while `general:layout` is
  still `dwindle`.
- **A workspace rule's `layout` applies even when the monitor it names is
  absent.** `monitor = "DP-1"` is a preference for where the workspace opens, not
  a condition on the rest of the rule, so `layout = "lua:custom_center"` on
  workspaces 1-5 followed this config onto a laptop that has no DP-1 at all: the
  workspaces fell back to `eDP-1` and took the ultrawide's centre-master layout
  with them. There is no per-monitor layout setting to express this properly
  (which is why the workspace ranges exist), so `hypr/monitors.lua` picks the
  machine first and emits only that machine's rules. It reads
  `/sys/class/drm/card*-eDP-1/status` to decide, because the kernel has that
  populated before Hyprland starts, unlike `hl.get_monitors()`, whose contents at
  config-parse time cannot be checked without restarting the session. Card
  numbering is not stable across boots, so the check loops over card indices
  rather than hardcoding `card2`.
- **Omarchy 4.5 numbers workspaces per monitor, in blocks of ten.** Every
  monitor gets workspaces 1-10 of its own; Hyprland still numbers them globally,
  so the first monitor seen owns 1-10, the next 11-20, and `SUPER + 3` goes to
  slot 3 of the focused monitor's block while the bar relabels it 3. The
  assignment is by EDID identity and persists in
  `~/.local/state/omarchy/monitor-workspaces` (block, connector, identity). On
  the desktop the Dell came up first and took block 0, so the ultrawide's
  `SUPER + 1` became workspace 11 and the `custom_center` rules on 1-5 stopped
  matching anything -- dwindle, no error anywhere. `hypr/monitors.lua` now reads
  the block from that file and pins the whole block. The file is written at
  `hyprland.start`, after the config has parsed, so the first login after the
  update pins by the hardcoded fallbacks and needs one `hyprctl reload`.
- **A layout picked from the bar outlives the `monitors.lua` rule, and stock has
  no way back to `custom_center`.** Clicking the active workspace saves the
  chosen mode to `~/.local/state/omarchy/workspace-layouts/<id>.lua`, which
  Omarchy loads after the user config, so its workspace rule beats the
  `custom_center` one -- a double click left the ultrawide floating across
  reloads. The stock toggle steps from any layout it does not know to dwindle,
  and landing on dwindle (Omarchy's default) deletes the saved file, so
  `custom_center` only came back at the next reload, with the bar showing
  tiling until then. Deleting the file and `hyprctl reload` restores it by hand;
  `omarchy-supplement-workspace-layout-toggle` puts it in the cycle. Hyprland
  reports neither a rule's layout nor what a saved mode replaced, which is why
  `hypr/monitors.lua` writes the list of `custom_center` workspaces out for it.
- **DisplayPort MST connector names are not stable, even within one boot.** The
  dock's two Dells arrive over MST, and the kernel names MST connectors as it
  walks the topology rather than by physical port: one login enumerated them as
  `DP-3` and `DP-6`, dropped `DP-6`, and brought the pair back as `DP-7` and
  `DP-10`. So `hypr/monitors.lua` cannot name a connector to spot the dock or
  to place either screen. It counts connected `card*-DP-*` entries under
  `/sys/class/drm` instead, inside the `eDP-1` branch so the desktop's `DP-1`
  ultrawide never counts, and addresses each Dell as `desc:<EDID string>`.
  Both are U2715H at the same resolution, so the serial at the end of that
  string is the only thing telling left from right; swapping the two constants
  is the whole fix if they come up reversed.
- **Quattro dropped `omarchy-swayosd-client`.** Volume feedback now goes
  through `omarchy-audio-output-volume raise|lower`.
- **strongSwan ignores the system CA store.** `update-ca-trust` is not enough:
  charon only trusts certificates in `/etc/swanctl/x509ca`. Without them the
  handshake fails with `no issuer certificate found` even though `trust list`
  shows the root as an anchor.
- **`swanctl` needs no sudo here.** charon creates `/run/charon.vici` as
  `root:root` mode 0660, so only the group blocks access. A systemd drop-in
  chgrps it to `wheel`, whose members can already become root. `swanctl
  --load-all` is the exception, it reads the rendered credentials under
  `/etc/swanctl` and still needs root.
- **An `EXIT` trap in a sourced script replaces the one in `install-all.sh`.**
  These scripts share a shell, and `install-vpn.sh` sets its own trap, so
  `install-all.sh` cannot rely on a trap to clean up after itself. Its sudo
  keep-alive loop therefore self-terminates on `kill -0 "$$"` instead.
- **A background sudo keep-alive does not survive this run.** `install-all.sh`
  asked for a second password around `install-php-pie.sh` — the first script with
  a sudo line in it after a long stretch that needs none, because the package
  helpers skip sudo entirely when every package is already installed. Refreshing sudo's timestamp
  in the background did not fix it, with either `sudo -n true` or `sudo -n -v`
  (only `-v` extends the timestamp at all; running a command just consumes the
  existing ticket). `install-all.sh` now uses `omarchy-sudo-passwordless` instead
  and does not rely on the credential cache. Why it held out is still unexplained,
  so re-check before trusting a keep-alive here again.
- **A full-width bar after `omarchy update` is the clone failing to load.** When
  the packaged bar changes shape, the old `koen.bar` clone can reference a type
  that no longer exists (`ScreenMoveRemap is not a type` after 4.6), and the shell
  logs `bar option koen.bar failed to load, falling back to omarchy.bar` and draws
  the stock, uncapped bar. Nothing is wrong with `shell.json`; re-running
  `install-omarchy-bar.sh` rebuilds the clone from the new packaged bar.
  `journalctl --user | grep "failed to load"` confirms it.
- **PIE cannot install from `install-all.sh`, even with passwordless sudo.**
  It refuses to elevate whenever stdin is not a terminal
  (`SudoRequiresInteractiveTerminal`), regardless of a NOPASSWD rule. So no
  installer here calls `pie install`; phpredis comes from `php-redis` instead.
  Modules that PIE built earlier are unowned files at the same paths the repo
  packages ship (`redis.so`, `sodium.so`), and pacman refuses the package on a
  file conflict until they are removed. The AUR `pie` itself pulls in
  `php-sodium`, so a leftover PIE-built `sodium.so` breaks installing PIE.
- **`omarchy-sudo-keepalive` has to be sourced, not run.** It kills its background
  loop from an `EXIT` trap, and executing it as a command reaches that trap
  immediately — so the loop is gone before it refreshes anything.
- **Removing a NOPASSWD rule takes the privilege that removes it.**
  `omarchy-sudo-passwordless` disables itself with `sudo rm` on the sudoers file
  followed by `sudo systemctl stop` on the expiry timer, and that second `sudo` has
  just lost the rule authorising it, so the tear-down asks for a password. Order
  matters more than it looks: `install-all.sh` does both in one `sudo` call and
  deletes the rule last.
- **`hyprctl dispatch` reports success no matter what; `hyprctl eval` does not.**
  A dispatch against a nonexistent address prints `ok` and exits 0, so no check may
  rely on its exit status -- assert on observed state instead. `hyprctl eval` is the
  exception: it exits 7 on a Lua error, which is what makes it worth using for the
  launch calls. (`hyprctl repl` is the one that prints a return value; `eval`
  swallows it.)
- **The MX Master's thumb button sends a canned `SUPER + TAB`, not a button.**
  Logitech's internal name for it is `App_Switch_Gesture`, and that is literally
  all it does: `evtest` on the Bluetooth node shows `KEY_LEFTMETA` + `KEY_TAB`
  and nothing else. It reports no button code of its own and -- the part that
  actually decides the design -- no direction, so holding it and moving the mouse
  is indistinguishable from clicking it. Nothing at the evdev layer can bind a
  hold-and-move gesture to it; the button (`cid` `0xc3`) has to be diverted over
  HID++ first so the mouse starts reporting raw XY of its own, which is what
  `logiops/logid.cfg` sets up.
  The reason it appeared to already work is a coincidence worth spelling out:
  Omarchy binds `SUPER + TAB` to "Next workspace", so the firmware keystroke was
  cycling workspaces by accident. Diverting the button takes that away, which is
  why the config binds a movement-free press (`direction: "None"`) back to
  `SUPER + TAB`.
- **The gestures fire on release, so they step rather than glide.**
  One gesture is one workspace, with no way to make it 1:1 with the mouse.
  Hyprland's smooth workspace drag is driven by libinput *touchpad swipe* events
  and there is no mouse-button equivalent to feed it -- the three- and
  four-finger gestures in `hypr/input.lua` are the only place that smoothness is
  available. Worth knowing before trying to tune it: the jump is inherent, not a
  setting that was missed.
- **`hyprctl dispatch` takes Lua now, and old-style argument lists fail.**
  Quattro's Hyprland wraps whatever follows `dispatch` as `return hl.dispatch(...)`
  and evaluates it, so the shell-style `hyprctl dispatch workspace e+1` -- correct
  for years -- dies with `')' expected near 'e'`. That is a *Lua parse error*
  about a command that looks nothing like Lua, which is why it reads as
  nonsense. Quoting does not rescue it: `hyprctl dispatch '"workspace", "e+1"'`
  parses and then fails with
  `hl.dispatch: expected a dispatcher (e.g. hl.dsp.window.close())`. The working
  form is the same dispatcher object the Lua config already uses:
  `hyprctl dispatch 'hl.dsp.focus({ workspace = "e+1" })'`. Find the right one by
  grepping `/usr/share/omarchy/default/hypr/bindings/` for the binding you want
  to imitate rather than guessing at the namespace.
  This cost a whole debugging session, because every layer underneath it was
  working perfectly and said so: the button was diverted, the mouse reported raw
  XY, the gesture matched its rule, and the daemon logged that it had run the
  command. The failure was one line on the daemon's stderr, which nothing was
  reading. When a chain like this "does nothing", check the far end first.
- **Prefer synthesised keystrokes over shelling out to `hyprctl`.**
  `logid` runs as a root system service with no `HYPRLAND_INSTANCE_SIGNATURE`, so
  it cannot reach the compositor socket at all -- but even with the environment
  handed to it, `hyprctl` is a moving target (see above) that fails at the end of
  a chain with nothing checking its exit status. `Keypress` actions inject real
  events through uinput, so the gestures ride Omarchy's own `SUPER + TAB`
  bindings and keep working through any future change to `hyprctl`'s grammar.
  The same argument applies to anything else tempted to drive Hyprland from a
  daemon.
- **jira-cli takes the token from the first of four places that answers, and the
  `.netrc` one matches on host *and* login.** The order is `$JIRA_API_TOKEN`, the
  config's own `api_token`, `~/.netrc`, then the keyring. `.netrc` is the only one
  that needs nothing exported per shell and survives a later `jira init`, which
  renames the old config to `.config.yml.bkp` and writes a fresh one from the API
  -- so an `api_token` put in the config disappears the first time the config is
  regenerated. The lookup is `machine == url.Host && login == login`, both exact,
  so an entry whose login is not the address in the config's `login` key is not a
  near miss: it is invisible, and the command fails as if unauthenticated.
  `install-jira-cli.sh` writes both from the same two constants for that reason.
- **`jira init` is fully non-interactive only once `--installation`, `--server`,
  `--login`, `--project` and `--board` are all passed.** It prompts for exactly
  what it was not given, and a missing one blocks a sourced `install-all.sh` run
  on a survey prompt with no way to answer it. `--force` covers the sixth prompt,
  the "config already exists, overwrite?" confirmation. `--board none` is a real
  answer meaning "no default board", not a board named none.
