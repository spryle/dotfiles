-- Personal keybinding overrides, loaded after Omarchy's defaults.
-- See everything that is bound with: omarchy menu keybindings --print

-- Gmail rather than HEY.
o.rebind("SUPER + SHIFT + E", "Email", { webapp = "https://mail.google.com/mail/u/1/#inbox" })

-- Typora rather than Omawrite.
o.rebind("SUPER + SHIFT + W", "Typora", "uwsm-app -- typora --enable-wayland-ime")

-- Omarchy defaults for apps I don't use.
for _, keys in ipairs({
  "SUPER + ALT + SHIFT + F",  -- File manager (cwd)
  "SUPER + SHIFT + ALT + M",  -- Music TUI
  "SUPER + SHIFT + G",        -- Signal
  "SUPER + SHIFT + A",        -- ChatGPT
  "SUPER + SHIFT + ALT + A",  -- Grok
  "SUPER + SHIFT + C",        -- HEY calendar
  "SUPER + SHIFT + ALT + E",  -- New HEY email
  "SUPER + SHIFT + CTRL + G", -- Google Messages
  "SUPER + SHIFT + X",        -- X
  "SUPER + SHIFT + ALT + X",  -- X post
}) do
  hl.unbind(keys)
end

-- Dictation keys from before Alt + Space and Right Alt became the defaults
-- (added by the Omarchy 4 upgrade). Remove these lines to give the keys back
-- to applications.
if o.dictation_installed and o.dictation_installed() then
  o.rebind("SUPER + CTRL + X", "Toggle dictation", "omarchy-dictation toggle")
  o.bind_hold("F9", "Start dictation (push-to-talk)", "omarchy-dictation start", "Stop dictation (push-to-talk)", "omarchy-dictation stop")
end
