-- Omarchy's default keybindings ($OMARCHY_PATH/default/hypr/bindings/*.lua),
-- with Omarchy-only commands swapped for standalone tools.
-- See every binding with SUPER + K.

local terminal = "kitty"
local browser = "librewolf"
local firefox = "firefox"
local private_browser = "cd ~/.local/share/mullvad-browser/ && ./start-mullvad-browser.desktop"
local file_manager = "dolphin"
local launcher = "pkill -x hyprlauncher || hyprlauncher"

------------------------------------------------------------------------------
-- Applications (bindings/applications.lua)
------------------------------------------------------------------------------

o.bind("SUPER + RETURN", "Terminal", terminal)
o.bind("SUPER + SHIFT + RETURN", "Browser", browser)
o.bind("SUPER + SHIFT + F", "File manager", file_manager)
o.bind("SUPER + B", "Browser (LibreWolf)", browser)
o.bind("SUPER + ALT + B", "Browser (Firefox)", firefox)
o.bind("SUPER + SHIFT + B", "Browser", browser)
o.bind("SUPER + SHIFT + ALT + B", "Browser (private: Mullvad)", private_browser)
o.bind("SUPER + SHIFT + N", "Editor", terminal .. " -e ${EDITOR:-nvim}")
o.bind("SUPER + SHIFT + D", "Discord", "discord")

------------------------------------------------------------------------------
-- Clipboard (bindings/clipboard.lua)
------------------------------------------------------------------------------

-- Send with explicit mods to the focused surface by omitting the window target.
-- The down/up split works around Hyprland send_shortcut sometimes leaving
-- synthetic key state stuck/repeating.
-- https://github.com/hyprwm/Hyprland/discussions/14099
local function send_shortcut_once(mods, key)
  return function()
    hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))

    hl.timer(function()
      hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
    end, { timeout = 50, type = "oneshot" })
  end
end

-- Uses the terminal tag from windows.lua. Dynamic tags carry a trailing "*".
local function active_window_is_terminal()
  local window = hl.get_active_window()
  if not window then
    return false
  end

  for _, tag in ipairs(window.tags or {}) do
    if tag:gsub("%*$", "") == "terminal" then
      return true
    end
  end

  return false
end

local function universal_clipboard_shortcut(default_mods, default_key, terminal_mods, terminal_key)
  return function()
    if active_window_is_terminal() then
      send_shortcut_once(terminal_mods, terminal_key)()
    else
      send_shortcut_once(default_mods, default_key)()
    end
  end
end

o.bind("SUPER + C", "Universal copy", universal_clipboard_shortcut("CTRL", "C", "CTRL", "Insert"))
o.bind("SUPER + V", "Universal paste", universal_clipboard_shortcut("CTRL", "V", "SHIFT", "Insert"))
o.bind("SUPER + X", "Universal cut", send_shortcut_once("CTRL", "X"))
o.bind("SUPER + CTRL + V", "Clipboard manager", o.tui(o.script("clipboard-menu")))

------------------------------------------------------------------------------
-- Tiling (bindings/tiling.lua)
------------------------------------------------------------------------------

local function active_window_selector()
  local window = hl.get_active_window()
  return window and ("address:" .. window.address), window
end

o.bind("SUPER + W", "Close window", hl.dsp.window.close())
o.bind("CTRL + ALT + DELETE", "Close all windows", function()
  for _, window in ipairs(hl.get_windows()) do
    hl.dispatch(hl.dsp.window.close({ window = "address:" .. window.address }))
  end
  hl.dispatch(hl.dsp.focus({ workspace = "1" }))
end)

o.bind("SUPER + J", "Toggle window split", hl.dsp.layout("togglesplit"))
o.bind("SUPER + P", "Pseudo window", hl.dsp.window.pseudo())
o.bind("SUPER + T", "Toggle window floating/tiling", hl.dsp.window.float({ action = "toggle" }))
o.bind("SUPER + F", "Full screen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
o.bind("SUPER + CTRL + F", "Tiled full screen", function()
  local window = hl.get_active_window()
  if not window then
    return
  end
  local client = window.fullscreen_client == 2 and 0 or 2
  hl.dispatch(hl.dsp.window.fullscreen_state({ internal = 0, client = client }))
end)
o.bind("SUPER + ALT + F", "Full width", hl.dsp.window.fullscreen({ mode = "maximized" }))

-- Pop window out: float, resize, center and pin it (omarchy-hyprland-window-pop).
o.bind("SUPER + O", "Pop window out (float & pin)", function()
  local selector, window = active_window_selector()
  if not window then
    return
  end

  if window.pinned then
    hl.dispatch(hl.dsp.window.pin({ window = selector }))
    hl.dispatch(hl.dsp.window.float({ window = selector, action = "toggle" }))
    hl.dispatch(hl.dsp.window.tag({ window = selector, tag = "-pop" }))
  else
    hl.dispatch(hl.dsp.window.float({ window = selector, action = "toggle" }))
    hl.dispatch(hl.dsp.window.resize({ window = selector, x = 1300, y = 900 }))
    hl.dispatch(hl.dsp.window.center({ window = selector }))
    hl.dispatch(hl.dsp.window.pin({ window = selector }))
    hl.dispatch(hl.dsp.window.alter_zorder({ window = selector, mode = "top" }))
    hl.dispatch(hl.dsp.window.tag({ window = selector, tag = "+pop" }))
  end
end)

-- Toggle the active workspace between dwindle and scrolling
-- (omarchy-hyprland-workspace-layout-toggle, without persisting it).
o.bind("SUPER + L", "Toggle workspace layout", function()
  local workspace = hl.get_active_workspace()
  if not workspace or workspace.special then
    return
  end

  local layout = workspace.tiled_layout == "dwindle" and "scrolling" or "dwindle"
  hl.workspace_rule({ workspace = tostring(workspace.id), layout = layout })
  hl.exec_cmd(o.notify("Workspace layout set to " .. layout))
end)

o.bind("SUPER + LEFT", "Focus on left window", hl.dsp.focus({ direction = "l" }))
o.bind("SUPER + RIGHT", "Focus on right window", hl.dsp.focus({ direction = "r" }))
o.bind("SUPER + UP", "Focus on above window", hl.dsp.focus({ direction = "u" }))
o.bind("SUPER + DOWN", "Focus on below window", hl.dsp.focus({ direction = "d" }))

-- Each monitor keeps one workspace (monitors.lua), so number keys pick
-- monitors and the windows on them instead of switching workspaces.

-- Monitors numbered by where they sit: left to right, then top to bottom.
local function monitors_in_order()
  local monitors = hl.get_monitors()
  table.sort(monitors, function(a, b)
    if a.x ~= b.x then
      return a.x < b.x
    end
    return a.y < b.y
  end)
  return monitors
end

local function point(value)
  return value.x or value[1], value.y or value[2]
end

-- Visible windows on the focused monitor, left column first, then top to bottom.
local function windows_on_active_monitor()
  local monitor = hl.get_active_monitor()
  local workspace = monitor and (monitor.active_special_workspace or monitor.active_workspace)
  if not workspace then
    return {}
  end

  local windows = {}
  for _, window in ipairs(hl.get_windows({ mapped = true })) do
    if not window.hidden and window.workspace and window.workspace.id == workspace.id then
      table.insert(windows, window)
    end
  end

  table.sort(windows, function(a, b)
    local ax, ay = point(a.at)
    local bx, by = point(b.at)
    if ax ~= bx then
      return ax < bx
    end
    return ay < by
  end)
  return windows
end

local function focus_window(window)
  hl.dispatch(hl.dsp.focus({ window = "address:" .. window.address }))
end

local function focus_window_on_monitor(index)
  return function()
    local window = windows_on_active_monitor()[index]
    if window then
      focus_window(window)
    end
  end
end

local function cycle_on_monitor(step)
  return function()
    local windows = windows_on_active_monitor()
    if #windows == 0 then
      return
    end

    local active = hl.get_active_window()
    local current = 0
    for index, window in ipairs(windows) do
      if active and window.address == active.address then
        current = index
        break
      end
    end

    if current == 0 then
      focus_window(windows[1])
    else
      focus_window(windows[(current - 1 + step) % #windows + 1])
    end
  end
end

local function focus_monitor(index)
  return function()
    local monitor = monitors_in_order()[index]
    if monitor then
      hl.dispatch(hl.dsp.focus({ monitor = monitor.name }))
    end
  end
end

local function move_window_to_monitor(index)
  return function()
    local monitor = monitors_in_order()[index]
    local workspace = monitor and monitor.active_workspace
    if workspace then
      hl.dispatch(hl.dsp.window.move({ workspace = tostring(workspace.id) }))
    end
  end
end

-- Keycodes 10-19 are the number row, whatever the keyboard layout.
for index = 1, 10 do
  local key = "code:" .. tostring(index + 9)
  o.bind("SUPER + " .. key, "Focus window " .. index .. " on this monitor", focus_window_on_monitor(index))
  o.bind("SUPER + ALT + " .. key, "Focus monitor " .. index, focus_monitor(index))
  o.bind("SUPER + SHIFT + ALT + " .. key, "Move window to monitor " .. index, move_window_to_monitor(index))
end

o.bind("SUPER + S", "Toggle scratchpad", hl.dsp.workspace.toggle_special("scratchpad"))
o.bind("SUPER + ALT + S", "Move window to scratchpad", hl.dsp.window.move({ workspace = "special:scratchpad", follow = false }))

o.bind("SUPER + TAB", "Next window on this monitor", cycle_on_monitor(1))
o.bind("SUPER + SHIFT + TAB", "Previous window on this monitor", cycle_on_monitor(-1))

o.bind("SUPER + SHIFT + LEFT", "Swap window to the left", hl.dsp.window.swap({ direction = "l" }))
o.bind("SUPER + SHIFT + RIGHT", "Swap window to the right", hl.dsp.window.swap({ direction = "r" }))
o.bind("SUPER + SHIFT + UP", "Swap window up", hl.dsp.window.swap({ direction = "u" }))
o.bind("SUPER + SHIFT + DOWN", "Swap window down", hl.dsp.window.swap({ direction = "d" }))

o.bind("ALT + TAB", "Focus on next window", hl.dsp.window.cycle_next())
o.bind("ALT + SHIFT + TAB", "Focus on previous window", hl.dsp.window.cycle_next({ next = false }))
o.bind("ALT + TAB", "Reveal active window on top", hl.dsp.window.bring_to_top())
o.bind("ALT + SHIFT + TAB", "Reveal active window on top", hl.dsp.window.bring_to_top())

o.bind("CTRL + ALT + TAB", "Focus on next monitor", hl.dsp.focus({ monitor = "+1" }))
o.bind("CTRL + ALT + SHIFT + TAB", "Focus on previous monitor", hl.dsp.focus({ monitor = "-1" }))

-- Keycodes 20/21 are the two keys right of 0 (' and ^ on Swiss German).
o.bind("SUPER + code:20", "Expand window left", hl.dsp.window.resize({ x = -100, y = 0, relative = true }))
o.bind("SUPER + code:21", "Shrink window left", hl.dsp.window.resize({ x = 100, y = 0, relative = true }))
o.bind("SUPER + SHIFT + code:20", "Shrink window up", hl.dsp.window.resize({ x = 0, y = -100, relative = true }))
o.bind("SUPER + SHIFT + code:21", "Expand window down", hl.dsp.window.resize({ x = 0, y = 100, relative = true }))

o.bind("SUPER + ALT + code:20", "Expand window left a little", hl.dsp.window.resize({ x = -25, y = 0, relative = true }))
o.bind("SUPER + ALT + code:21", "Shrink window left a little", hl.dsp.window.resize({ x = 25, y = 0, relative = true }))
o.bind("SUPER + SHIFT + ALT + code:20", "Shrink window up a little", hl.dsp.window.resize({ x = 0, y = -25, relative = true }))
o.bind("SUPER + SHIFT + ALT + code:21", "Expand window down a little", hl.dsp.window.resize({ x = 0, y = 25, relative = true }))

o.bind("SUPER + CTRL + code:20", "Expand window left a lot", hl.dsp.window.resize({ x = -300, y = 0, relative = true }))
o.bind("SUPER + CTRL + code:21", "Shrink window left a lot", hl.dsp.window.resize({ x = 300, y = 0, relative = true }))
o.bind("SUPER + CTRL + SHIFT + code:20", "Shrink window up a lot", hl.dsp.window.resize({ x = 0, y = -300, relative = true }))
o.bind("SUPER + CTRL + SHIFT + code:21", "Expand window down a lot", hl.dsp.window.resize({ x = 0, y = 300, relative = true }))

o.bind("SUPER + mouse_down", "Next window on this monitor", cycle_on_monitor(1))
o.bind("SUPER + mouse_up", "Previous window on this monitor", cycle_on_monitor(-1))

o.bind("SUPER + mouse:272", "Move window", hl.dsp.window.drag(), { mouse = true })
o.bind("SUPER + mouse:273", "Resize window", hl.dsp.window.resize(), { mouse = true })

o.bind("SUPER + G", "Toggle window grouping", hl.dsp.group.toggle())
o.bind("SUPER + ALT + G", "Move active window out of group", hl.dsp.window.move({ out_of_group = true }))

o.bind("SUPER + ALT + LEFT", "Move window to group on left", hl.dsp.window.move({ into_group = "l" }))
o.bind("SUPER + ALT + RIGHT", "Move window to group on right", hl.dsp.window.move({ into_group = "r" }))
o.bind("SUPER + ALT + UP", "Move window to group on top", hl.dsp.window.move({ into_group = "u" }))
o.bind("SUPER + ALT + DOWN", "Move window to group on bottom", hl.dsp.window.move({ into_group = "d" }))

o.bind("SUPER + ALT + TAB", "Next window in group", hl.dsp.group.next())
o.bind("SUPER + ALT + SHIFT + TAB", "Previous window in group", hl.dsp.group.prev())

o.bind("SUPER + CTRL + LEFT", "Move grouped window focus left", hl.dsp.group.prev())
o.bind("SUPER + CTRL + RIGHT", "Move grouped window focus right", hl.dsp.group.next())

o.bind("SUPER + ALT + mouse_down", "Next window in group", hl.dsp.group.next())
o.bind("SUPER + ALT + mouse_up", "Previous window in group", hl.dsp.group.prev())

------------------------------------------------------------------------------
-- Utilities (bindings/utilities.lua)
------------------------------------------------------------------------------

o.bind("SUPER + SPACE", "App launcher", launcher)
o.bind("SUPER + ALT + SPACE", "App launcher", launcher)
o.bind("SUPER + ESCAPE", "System menu", o.tui(o.script("system-menu")))
o.bind("XF86PowerOff", "Power menu", o.tui(o.script("system-menu")), { locked = true })

-- Write the described bindings to a file and page through them.
o.bind("SUPER + K", "Keybindings", function()
  local path = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/hypr-keybindings.txt"
  local file = io.open(path, "w")
  if not file then
    return
  end

  for _, binding in ipairs(o.bindings) do
    file:write(string.format("%-36s %s\n", binding.keys, binding.description))
  end
  file:close()

  hl.exec_cmd(o.tui("less " .. o.shell_quote(path)))
end)

o.bind("SUPER + SHIFT + SPACE", "Toggle top bar", "pkill -SIGUSR1 -x waybar")

-- Transparency for the focused window (omarchy-hyprland-window-transparency-toggle).
o.bind("SUPER + BACKSPACE", "Toggle window transparency", function()
  local selector = active_window_selector()
  if selector then
    hl.dispatch(hl.dsp.window.set_prop({ window = selector, prop = "opaque", value = "toggle" }))
  end
end)

-- Gaps and borders on/off (Omarchy's window-no-gaps toggle). Resets on reload.
local no_gaps = false
o.bind("SUPER + SHIFT + BACKSPACE", "Toggle window gaps", function()
  no_gaps = not no_gaps
  if no_gaps then
    hl.config({ general = { gaps_in = 0, gaps_out = 0, border_size = 0 } })
  else
    hl.config({ general = { gaps_in = 5, gaps_out = 10, border_size = 2 } })
  end
end)

-- xkbcommon names the comma keysym "comma"; the upper-case "COMMA" does not match.
o.bind("SUPER + comma", "Dismiss last notification", "dunstctl close")
o.bind("SUPER + SHIFT + comma", "Dismiss all notifications", "dunstctl close-all")
o.bind("SUPER + CTRL + comma", "Toggle silencing notifications", "dunstctl set-paused toggle")
o.bind("SUPER + ALT + comma", "Invoke last notification", "dunstctl action")
o.bind("SUPER + SHIFT + ALT + comma", "Restore last notification from history", "dunstctl history-pop")

o.bind("SUPER + CTRL + I", "Toggle locking on idle", o.script("idle-toggle"))
o.bind("SUPER + CTRL + N", "Toggle nightlight", o.script("nightlight-toggle"))

o.bind("PRINT", "Screenshot", o.script("screenshot"))
o.bind("ALT + PRINT", "Screenrecording", o.script("screenrecord-toggle"))
o.bind("SUPER + PRINT", "Color picker", "pkill hyprpicker || hyprpicker -a")

o.bind("SUPER + CTRL + ALT + T", "Show time", "notify-send -u low \"$(date +'%A %H:%M  —  %d %B %Y')\"")

o.bind("SUPER + CTRL + A", "Audio", "pavucontrol")
o.bind("SUPER + CTRL + B", "Bluetooth", "blueman-manager")
o.bind("SUPER + CTRL + T", "Activity", o.tui("btop"))

o.bind("SUPER + CTRL + Z", "Zoom in", function()
  local zoom = hl.get_config("cursor.zoom_factor") or 1
  hl.config({ cursor = { zoom_factor = zoom + 1 } })
end)

o.bind("SUPER + CTRL + ALT + Z", "Reset zoom", function()
  hl.config({ cursor = { zoom_factor = 1 } })
end)

o.bind("SUPER + CTRL + L", "Lock system", "pidof hyprlock || hyprlock")

------------------------------------------------------------------------------
-- Media (bindings/media.lua)
------------------------------------------------------------------------------

o.bind("XF86AudioRaiseVolume", "Volume up", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", { locked = true, repeating = true })
o.bind("XF86AudioLowerVolume", "Volume down", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", { locked = true, repeating = true })
o.bind("XF86AudioMute", "Mute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", { locked = true })
o.bind("XF86AudioMicMute", "Mute microphone", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", { locked = true })
o.bind("XF86MonBrightnessUp", "Brightness up", "brightnessctl -e4 -n2 set 5%+", { locked = true, repeating = true })
o.bind("XF86MonBrightnessDown", "Brightness down", "brightnessctl -e4 -n2 set 5%-", { locked = true, repeating = true })

-- Precise volume and brightness controls.
o.bind("ALT + XF86AudioRaiseVolume", "Volume up precise", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 1%+", { locked = true, repeating = true })
o.bind("ALT + XF86AudioLowerVolume", "Volume down precise", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%-", { locked = true, repeating = true })
o.bind("ALT + XF86MonBrightnessUp", "Brightness up precise", "brightnessctl -e4 -n2 set 1%+", { locked = true, repeating = true })
o.bind("ALT + XF86MonBrightnessDown", "Brightness down precise", "brightnessctl -e4 -n2 set 1%-", { locked = true, repeating = true })

-- Media controls.
o.bind("XF86AudioNext", "Next track", "playerctl next", { locked = true })
o.bind("ALT + XF86AudioPlay", "Next track", "playerctl next", { locked = true })
o.bind("XF86AudioPause", "Pause", "playerctl play-pause", { locked = true })
o.bind("XF86AudioPlay", "Play", "playerctl play-pause", { locked = true })
o.bind("XF86AudioPrev", "Previous track", "playerctl previous", { locked = true })
o.bind("ALT + SHIFT + XF86AudioPlay", "Previous track", "playerctl previous", { locked = true })
o.bind("XF86Eject", "Eject media", "eject", { locked = true })
