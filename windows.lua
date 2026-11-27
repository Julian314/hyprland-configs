-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- Omarchy's default/hypr/windows.lua with the app rules that apply here merged in.

o.window(".*", { suppress_event = "maximize" })

-- Tag all windows for default opacity (apps can override with -default-opacity tag).
o.window(".*", { tag = "+default-opacity" })

-- Fix some dragging issues with XWayland.
o.window(
  {
    class = "^$",
    title = "^$",
    xwayland = true,
    float = true,
    fullscreen = false,
    pin = false,
  },
  { no_focus = true }
)

-- Terminal tag, used by the universal copy/paste bindings.
o.window("(Alacritty|kitty|com.mitchellh.ghostty|foot|org\\.codeberg\\.dnkl\\.foot|wezterm|TUI\\..*)", { tag = "+terminal" })

-- Terminals bring their own see-through background (kitty/kitty.conf,
-- background_opacity) so the cheat-sheet wallpaper shows through. Keep the
-- window itself opaque so the text stays crisp.
o.window({ tag = "terminal" }, { tag = "-default-opacity", opacity = "1 1" })

-- Browser tags and styling.
o.window("((google-)?[cC]hrom(e|ium)|[bB]rave-browser|[mM]icrosoft-edge|Vivaldi-stable|helium)", { tag = "+chromium-based-browser" })
o.window("([fF]irefox|zen|librewolf|[mM]ullvad[ -][bB]rowser|Tor Browser)", { tag = "+firefox-based-browser" })
o.window({ tag = "chromium-based-browser" }, { tag = "-default-opacity", tile = true, opacity = "1.0 0.985" })
o.window({ tag = "firefox-based-browser" }, { tag = "-default-opacity", opacity = "1.0 0.985" })

-- Don't lock/idle while a browser is fullscreen, e.g. watching a movie.
o.window({ tag = "firefox-based-browser" }, { idle_inhibit = "fullscreen" })
o.window({ tag = "chromium-based-browser" }, { idle_inhibit = "fullscreen" })

-- Hide screen sharing notification windows.
o.window({ title = ".*is sharing.*" }, { workspace = "special silent" })

-- Picture-in-picture overlays.
o.window({ title = "(Picture.?in.?[Pp]icture)" }, { tag = "+pip" })
o.window({ tag = "pip" }, {
  tag = "-default-opacity",
  float = true,
  pin = true,
  size = { 600, 338 },
  keep_aspect_ratio = true,
  border_size = 0,
  opacity = "1 1",
  move = { "(monitor_w-window_w-40)", "(monitor_h*0.04)" },
})

-- Apply default opacity after apps have had a chance to opt out.
o.window({ tag = "default-opacity" }, { opacity = "0.985 0.96" })

-- Floating windows.
o.window({ tag = "floating-window" }, { float = true })
o.window({ tag = "floating-window" }, { center = true })
o.window({ tag = "floating-window" }, { size = { 875, 600 } })

o.window(
  "(TUI.float|imv|mpv|org.pulseaudio.pavucontrol|blueman-manager|nm-connection-editor|org.kde.polkit-kde-authentication-agent-1|xdg-desktop-portal-gtk|xdg-desktop-portal-kde)",
  { tag = "+floating-window" }
)
o.window({
  class = "(org.kde.dolphin|org.gnome.Nautilus|librewolf|firefox|discord)",
  title = "^(Open.*Files?|Open [F|f]older.*|Save.*Files?|Save.*As|Save|All Files|.*wants to [open|save].*|[C|c]hoose.*)",
}, { tag = "+floating-window" })

-- No transparency on media windows.
o.window("^(zoom|vlc|mpv|org.kde.kdenlive|com.obsproject.Studio|com.github.PintaProject.Pinta|imv|steam_app_.*)$", {
  tag = "-default-opacity",
})
o.window("^(zoom|vlc|mpv|org.kde.kdenlive|com.obsproject.Studio|com.github.PintaProject.Pinta|imv|steam_app_.*)$", {
  opacity = "1 1",
})

-- Popped window rounding (SUPER + O).
o.window({ tag = "pop" }, { rounding = 8 })

-- Prevent idle while open.
o.window({ tag = "noidle" }, { idle_inhibit = "always" })

-- Hyprland-run.
o.window("hyprland-run", { move = "20 monitor_h-120", float = true })
