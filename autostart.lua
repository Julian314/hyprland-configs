hl.on("hyprland.start", function()
  -- Slow app launch fix -- set systemd vars before starting session services.
  hl.exec_cmd("systemctl --user import-environment $(env | cut -d'=' -f 1)")
  hl.exec_cmd("dbus-update-activation-environment --systemd --all")

  -- Stand-ins for the Omarchy shell: polkit agent, notifications, bar, idle lock.
  hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
  hl.exec_cmd("dunst -config " .. o.shell_quote(o.config_dir .. "/dunst/dunstrc"))
  hl.exec_cmd("waybar")
  hl.exec_cmd("hypridle")

  -- Cheat-sheet wallpapers (hyprpaper.conf, wallpapers/gen_cheatsheets.py).
  hl.exec_cmd("hyprpaper")

  -- Clipboard history for SUPER + CTRL + V.
  hl.exec_cmd("wl-paste --type text --watch cliphist store")
  hl.exec_cmd("wl-paste --type image --watch cliphist store")

  -- ProtonVPN: wait for network + keyring, retry a few times.
  hl.exec_cmd("sh -c 'nm-online -q -t 30; sleep 5; for i in 1 2 3; do protonvpn connect && break; sleep 10; done'")
end)

-- Extra autostart processes.
-- o.launch_on_start("my-service")
