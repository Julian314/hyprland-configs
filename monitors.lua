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

-- One fixed workspace per monitor, numbered left to right. Number keys pick
-- windows and monitors rather than workspaces (see bindings.lua).
hl.workspace_rule({ workspace = "1", monitor = "HDMI-A-1", default = true, persistent = true })
hl.workspace_rule({ workspace = "2", monitor = "HDMI-A-2", default = true, persistent = true })
hl.workspace_rule({ workspace = "3", monitor = "DP-1", default = true, persistent = true })
