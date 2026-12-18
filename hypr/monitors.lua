-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List current monitors and supported resolutions with: hyprctl monitors all

-- --- Which machine is this? ---
-- This repo is installed on two machines with different screens: a desktop with
-- an AOC ultrawide and a Dell above it, and an XPS 15 that has its internal
-- panel alone when undocked and two Dell U2715H over the dock when docked. The
-- layouts differ, and a workspace rule's layout applies whether or not the
-- monitor the rule names is attached -- so "workspaces 1-5 are custom_center on
-- DP-1" also lands on the XPS's panel, which has no DP-1 and no use for a
-- centre-master layout. Hence a branch rather than one shared set of rules.
--
-- The connector is read out of /sys/class/drm rather than asked for with
-- hl.get_monitors(). The kernel has filled in connector status before Hyprland
-- is even started, so /sys answers the same during the initial config parse as
-- it does on a later `hyprctl reload`, whereas hl.get_monitors() depends on the
-- backend having enumerated outputs by the time the config is read. Whether it
-- has is untested here -- confirming it either way means restarting Hyprland and
-- losing the session -- so this deliberately sidesteps the question instead of
-- betting on the answer.
local function output_connected(output)
  -- Card numbering is not stable across boots (the XPS panel is card2-eDP-1
  -- today), so try each card instead of hardcoding one.
  for card = 0, 9 do
    local status = io.open(("/sys/class/drm/card%d-%s/status"):format(card, output), "r")

    if status then
      local connected = status:read("l") == "connected"
      status:close()

      if connected then
        return true
      end
    end
  end

  return false
end

-- --- Spotting the dock ---
-- The dock's two screens arrive over DisplayPort MST, and MST connector names
-- are allocated as the topology is walked rather than fixed to a physical port.
-- They are not stable even within one boot: a login with both Dells attached
-- enumerated DP-3 and DP-6, dropped DP-6, and came back with DP-7 and DP-10.
-- So the dock is detected by counting connected DP outputs rather than by
-- naming one, and the monitors below are matched on the EDID string (`desc:`)
-- rather than on a connector that will be called something else tomorrow.
--
-- This only has to tell "docked" from "XPS on its own": it is called inside the
-- eDP-1 branch, so the desktop's DP-1 ultrawide never reaches it.
local function dp_outputs_connected()
  local connected = 0

  for card = 0, 9 do
    for port = 1, 16 do
      local status = io.open(("/sys/class/drm/card%d-DP-%d/status"):format(card, port), "r")

      if status then
        if status:read("l") == "connected" then
          connected = connected + 1
        end
        status:close()
      end
    end
  end

  return connected
end

-- The two Dells are the same make, model and resolution, so the serial in the
-- EDID is the only thing telling them apart. Swap these two constants if the
-- screens come out the wrong way round -- nothing else needs to change.
local DELL_LEFT = "desc:Dell Inc. DELL U2715H GH85D7B51B6S"
local DELL_RIGHT = "desc:Dell Inc. DELL U2715H GH85D7AH0WYS"

-- --- Workspace blocks + per-monitor layout ---
-- Hyprland has no per-monitor layout setting, only per-workspace. So every
-- workspace a monitor owns pins the layout we want for that screen.
--
-- Since Omarchy 4.5 every monitor has workspaces 1-10 of its own (see
-- default/hypr/monitor-workspaces.lua). Hyprland still numbers workspaces
-- globally, so each monitor owns a block of ten: SUPER + 3 on a monitor holding
-- block 1 lands on workspace 13, and the bar relabels it 3. Which monitor holds
-- which block is decided the first time it is seen and remembered in
-- ~/.local/state/omarchy/monitors/workspaces (Omarchy 4.6 moved it there from
-- ~/.local/state/omarchy/monitor-workspaces), one line per monitor: block,
-- connector while plugged in, identity (the EDID make, model and serial). The
-- bar reads that same file. A workspace rule names the global number, so the
-- ranges pinned here follow the block instead of assuming 1-10 -- which is what
-- silently handed the ultrawide dwindle after the 4.5 update, when it turned
-- out to hold block 1.
--
-- The dock's Dells are looked up by identity, since their MST connector names
-- change between logins (see above) while the EDID serial does not.
--
--   XPS 15 (eDP-1)                -> its block, dwindle
--     Dell U2715H (middle, docked) -> its block, dwindle
--     Dell U2715H (right, docked)  -> its block, dwindle
--   AOC ultrawide (DP-1, bottom)  -> its block, lua:custom_center
--   Dell P2418D   (HDMI-A-1, top) -> its block, dwindle
local SLOTS = 10

-- `output` is a connector ("DP-1") or a `desc:` monitor string. `fallback` is
-- the block Omarchy will hand out when the state file has not been written yet:
-- it runs at hyprland.start, after this config has parsed, so the very first
-- login after the 4.5 update pins by the fallbacks and a `hyprctl reload` sets
-- things straight. Omarchy gives an internal panel block 0 whatever else is
-- plugged in, and the rest blocks in Hyprland monitor-id order.
local function block_of(output, fallback)
  local identity = output:gsub("^desc:", "")
  local state = require("default.hypr.paths").state_home .. "/omarchy/monitors/workspaces"
  local file = io.open(state, "r")

  if not file then
    return fallback
  end

  for line in file:lines() do
    local block, connector, seen = line:match("^(%d+)\t([^\t]*)\t(.+)$")

    if block and (connector == output or seen == identity) then
      file:close()
      return tonumber(block)
    end
  end

  file:close()
  return fallback
end

-- Hyprland reports neither a workspace rule's layout nor, once a saved mode from
-- the bar overrides it, the layout the workspace started with. The layout toggle
-- (omarchy/bin/omarchy-supplement-workspace-layout-toggle) reads this list to
-- know which workspaces have custom_center to cycle back to.
local custom_center_workspaces = {}

local function record_custom_center()
  local dir = require("default.hypr.paths").state_home .. "/omarchy-supplement"
  local path = dir .. "/custom-center-workspaces"
  local file = io.open(path, "w")

  if not file then
    os.execute(("mkdir -p %q"):format(dir))
    file = io.open(path, "w")
  end

  if file then
    file:write(table.concat(custom_center_workspaces, "\n"), "\n")
    file:close()
  end
end

local function pin_workspaces(monitor, layout, block)
  for slot = 1, SLOTS do
    if layout == "lua:custom_center" then
      table.insert(custom_center_workspaces, tostring(block * SLOTS + slot))
    end

    hl.workspace_rule({
      workspace = tostring(block * SLOTS + slot),
      monitor = monitor,
      layout = layout,

      -- The first workspace of each block is the one that monitor opens on at
      -- startup. `or nil` keeps the key off the other rules entirely.
      default = slot == 1 or nil,
    })
  end
end

-- An internal panel means the XPS; the desktop has no eDP output at all.
if output_connected("eDP-1") then
  hl.monitor({ output = "eDP-1", mode = "1920x1200@59.95", position = "0x0", scale = 1 })

  -- Stock dwindle everywhere. custom_center is built around the ultrawide's
  -- 5120px -- it hands the middle half to masters and stacks slaves down the
  -- quarters either side, which at 1920px leaves three columns too narrow to
  -- work in. dwindle is also Hyprland's `general:layout` default, so this pins
  -- what would happen anyway; it is spelled out so the file says which layout
  -- each screen is meant to have rather than leaving one to inference.
  pin_workspaces("eDP-1", "dwindle", block_of("eDP-1", 0))

  if dp_outputs_connected() >= 2 then
    -- Docked: the panel keeps the far left, the Dells run off to the right.
    hl.monitor({ output = DELL_LEFT, mode = "2560x1440@59.95", position = "1920x0", scale = 1 })
    hl.monitor({ output = DELL_RIGHT, mode = "2560x1440@59.95", position = "4480x0", scale = 1 })

    pin_workspaces(DELL_LEFT, "dwindle", block_of(DELL_LEFT, 1))
    pin_workspaces(DELL_RIGHT, "dwindle", block_of(DELL_RIGHT, 2))
  end
else
  -- The Dell monitor (top, centered above the ultrawide).
  hl.monitor({ output = "HDMI-A-1", mode = "2560x1440@59.95", position = "1280x0", scale = 1 })

  -- The AOC ultrawide (primary, bottom).
  hl.monitor({ output = "DP-1", mode = "5120x1440@120.00", position = "0x1440", scale = 1 })

  -- The fallbacks are the blocks Omarchy handed out on this desktop, where
  -- HDMI-A-1 comes up with the lower monitor id.
  pin_workspaces("DP-1", "lua:custom_center", block_of("DP-1", 1))
  pin_workspaces("HDMI-A-1", "dwindle", block_of("HDMI-A-1", 0))

  -- Hyprland starts with focus on the lowest monitor id, which is the Dell here,
  -- and autostarted apps (Slack) open on the focused monitor. Start on the
  -- ultrawide instead. Order against Omarchy's own hyprland.start reconcile does
  -- not matter: it only restores whichever monitor was focused before it ran.
  hl.on("hyprland.start", function()
    if hl.get_monitor("DP-1") then
      hl.dispatch(hl.dsp.focus({ monitor = "DP-1" }))
    end
  end)

  -- Focusing at hyprland.start alone stopped being enough with Omarchy 4.6:
  -- something later in startup hands focus back to the Dell, and with Hyprland's
  -- debug log off there is no trace of what. So for the first minute of the
  -- session, a window that opens on the Dell is also carried to the ultrawide.
  --
  -- The minute is counted from the start time in HYPRLAND_INSTANCE_SIGNATURE
  -- (<hash>_<epoch>_<ns>) rather than from a flag set at hyprland.start: Lua
  -- state is rebuilt on every reload, and Omarchy can reload during startup.
  local started = tonumber((os.getenv("HYPRLAND_INSTANCE_SIGNATURE") or ""):match("_(%d+)_%d+$"))

  hl.on("window.open", function(window)
    if not started or os.time() - started > 60 then
      return
    end

    local ultrawide = hl.get_monitor("DP-1")

    -- Special workspaces (negative ids) hold the scratchpad and Omarchy's own
    -- hidden windows, which have to stay where their rules put them.
    if not (window and window.monitor and window.workspace and ultrawide and ultrawide.active_workspace)
      or window.monitor.name ~= "HDMI-A-1"
      or window.workspace.id < 0 then
      return
    end

    hl.dispatch(hl.dsp.window.move({
      workspace = tostring(ultrawide.active_workspace.id),
      follow = true,
      window = "address:" .. window.address,
    }))
  end)
end

record_custom_center()
