-- Personal window rules. Not one of the files Omarchy's hyprland.lua loads, so
-- install.sh appends the require line.

-- World of Warcraft, launched via Lutris/umu and running under XWayland.
--
-- Its class has been the generic `steam_app_default`, which other Lutris games
-- share, and depends on how the launcher starts it, so accept any Proton class
-- but match the title too. Confirm both values with:
--
--   hyprctl clients -j | grep -A5 -i warcraft
--
-- fullscreen    take the whole monitor on open, no manual SUPER+F
-- tag +game     Omarchy's game handling (keeps the touchpad alive while keys
--               are held, hides an idle cursor)
-- idle_inhibit  no screensaver or lock mid-session
o.window({ class = "^steam_(app_.*|proton)$", title = "^World of Warcraft$" }, {
  fullscreen = true,
  tag = "+game",
  idle_inhibit = "fullscreen",
})
