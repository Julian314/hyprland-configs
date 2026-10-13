-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List current monitors and supported resolutions with: hyprctl monitors all

-- Center: main screen.
hl.monitor({
  output = "HDMI-A-2",
  mode = "preferred",
  position = "0x0",
  scale = 1,
})

-- Left: vertical screen (transform 1 = 90°).
hl.monitor({
  output = "HDMI-A-1",
  mode = "preferred",
  position = "-1080x-840",
  scale = 1,
  transform = 1,
})

-- Right: 1440p screen.
hl.monitor({
  output = "DP-1",
  mode = "2560x1440",
  position = "1920x-180",
  scale = 1,
})

-- Monitors in the order SUPER + ALT + 1-3 picks them: left, center, right.
o.monitor_order = { "HDMI-A-1", "HDMI-A-2", "DP-1" }

-- Each monitor gets its own workspaces 1-9: monitor n holds workspaces n1-n9,
-- so SUPER + 1-9 only ever changes the focused monitor (see bindings.lua).
for index, output in ipairs(o.monitor_order) do
  for slot = 1, 9 do
    hl.workspace_rule({
      workspace = tostring(index * 10 + slot),
      monitor = output,
      default = slot == 1,
      persistent = slot == 1,
    })
  end
end
