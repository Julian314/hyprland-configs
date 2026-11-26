-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List current monitors and supported resolutions with: hyprctl monitors all

-- Monitors are matched by description (make, model, serial), not by port name
-- (HDMI-A-1, HDMI-A-2, ...). The kernel can number the two HDMI ports
-- differently from one boot to the next, which swapped the layout.
local left = "desc:Philips Consumer Electronics Company PHL27E1N1300A UHB2624009745"
local center = "desc:AOC 27B2 0x000020FF"
local right = "desc:Acer Technologies KG271U TATEE0028511"

-- Center: main screen (AOC).
hl.monitor({
  output = center,
  mode = "preferred",
  position = "0x0",
  scale = 1,
})

-- Left: vertical screen (Philips, transform 1 = 90°).
hl.monitor({
  output = left,
  mode = "preferred",
  position = "-1080x-840",
  scale = 1,
  transform = 1,
})

-- Right: 1440p screen (Acer).
hl.monitor({
  output = right,
  mode = "2560x1440",
  position = "1920x-180",
  scale = 1,
})

-- Monitors in the order SUPER + ALT + 1-3 picks them: left, center, right.
o.monitor_order = { left, center, right }

-- Each monitor gets its own workspaces 1-9: monitor n holds workspaces n1-n9,
-- so SUPER + 1-9 only ever changes the focused monitor (see bindings.lua).
-- Workspaces 1-5 are persistent so waybar always shows them, like Omarchy.
for index, output in ipairs(o.monitor_order) do
  for slot = 1, 9 do
    hl.workspace_rule({
      workspace = tostring(index * 10 + slot),
      monitor = output,
      default = slot == 1,
      persistent = slot <= 5,
    })
  end
end
