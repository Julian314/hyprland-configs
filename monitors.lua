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
