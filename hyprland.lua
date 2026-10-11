-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/
--
-- Standalone port of the Omarchy Hyprland setup (keybindings, look'n'feel,
-- window rules) for a plain Arch install. Same file split as Omarchy's
-- ~/.config/hypr, so the two machines stay easy to compare.

-- An empty XDG_CONFIG_HOME counts as unset (XDG Base Directory spec).
local xdg_config_home = os.getenv("XDG_CONFIG_HOME")
if xdg_config_home == nil or xdg_config_home == "" then
  xdg_config_home = os.getenv("HOME") .. "/.config"
end
local config_dir = xdg_config_home .. "/hypr"

-- Make sibling files requirable and drop cached copies so `hyprctl reload`
-- picks up edits (same idea as Omarchy's default/hypr/bootstrap.lua).
local modules = { "helpers", "envs", "monitors", "input", "looknfeel", "windows", "bindings", "autostart" }
for _, module in ipairs(modules) do
  package.loaded[module] = nil
end
local module_path = config_dir .. "/?.lua;"
if package.path:sub(1, #module_path) ~= module_path then
  package.path = module_path .. package.path
end
hypr_config_dir = config_dir

require("helpers")
require("envs")
require("monitors")
require("input")
require("looknfeel")
require("windows")
require("bindings")
require("autostart")
