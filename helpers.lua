-- Shared helpers, trimmed from Omarchy's default/hypr/helpers.lua so bindings
-- and window rules read the same on both machines.

o = o or {}

-- Set by hyprland.lua before anything is required.
o.config_dir = hypr_config_dir

-- Every described binding, in order, for the SUPER + K cheatsheet.
o.bindings = {}

function o.shell_quote(value)
  return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

function o.bind(keys, description, dispatcher, options)
  local opts = options or {}

  if description then
    opts.description = description
    table.insert(o.bindings, { keys = keys, description = description })
  end

  if type(dispatcher) == "string" then
    dispatcher = hl.dsp.exec_cmd(dispatcher)
  end

  return hl.bind(keys, dispatcher, opts)
end

function o.exec_on_start(command)
  hl.on("hyprland.start", function()
    hl.exec_cmd(command)
  end)
end

-- Omarchy wraps launches in uwsm-app; this system doesn't use uwsm.
o.launch_on_start = o.exec_on_start

function o.notify(message)
  return "notify-send -u low " .. o.shell_quote(message)
end

-- Run a command in a small floating terminal (see the TUI.float window rule).
function o.tui(command)
  return "kitty --class TUI.float -e sh -c " .. o.shell_quote(command)
end

function o.script(name)
  return o.shell_quote(o.config_dir .. "/scripts/" .. name)
end

function o.window(match, rules)
  rules.match = rules.match or {}

  if type(match) == "string" then
    rules.match.class = match
  else
    for key, value in pairs(match) do
      rules.match[key] = value
    end
  end

  hl.window_rule(rules)
end
