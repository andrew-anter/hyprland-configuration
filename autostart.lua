-------------------
---- AUTOSTART ----
-------------------
-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--

hl.on("hyprland.start", function()
	hl.exec_cmd("uwsm app -- nm-applet")
	hl.exec_cmd("uwsm app -- waypaper --restore")
	hl.exec_cmd("uwsm app -- waybar")
	hl.exec_cmd("uwsm app -- hypridle")
	-- Headless output the TV mirrors (see hyprland.lua: `mirrorling monitor
	-- virtual`). Hyprland drops it on every restart; the monitor rule and the
	-- workspace-6 binding apply as soon as it appears.
	hl.exec_cmd("hyprctl output create headless mirrorling")
end)
