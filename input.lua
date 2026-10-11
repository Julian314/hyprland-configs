-- https://wiki.hypr.land/Configuring/Basics/Variables/#input
-- Omarchy's input defaults with a Swiss German layout.

hl.config({
  input = {
    kb_layout = "ch",
    kb_variant = "de",
    kb_model = "105",
    -- CapsLock is the compose key; both Shifts together toggle Caps Lock
    -- (released again by the next lone Shift).
    kb_options = "compose:caps,shift:both_capslock_cancel",
    kb_rules = "",
    follow_mouse = 1,
    sensitivity = 0,

    repeat_rate = 40,
    repeat_delay = 250,
    numlock_by_default = true,

    touchpad = {
      natural_scroll = false,
      clickfinger_behavior = true,
      scroll_factor = 0.4,
    },
  },

  misc = {
    key_press_enables_dpms = true,
    mouse_move_enables_dpms = true,
  },
})

-- Scroll nicely in the terminal.
o.window("(Alacritty|kitty|foot)", { scroll_touchpad = 1.5 })
o.window("com.mitchellh.ghostty", { scroll_touchpad = 0.2 })
