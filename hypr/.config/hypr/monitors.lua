-- Personal monitor overrides, loaded after Omarchy's defaults.
-- A scale chosen in the bar's monitor panel is saved per monitor in
-- ~/.local/state/omarchy/monitors/settings and wins over this file.

-- 3x: the Blade's 13" 4K panel is unreadably small at the automatic scale.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 3 })
hl.env("GDK_SCALE", "3")
