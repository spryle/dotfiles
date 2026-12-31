-- Personal input overrides, loaded after Omarchy's defaults. Repeat rate,
-- numlock and touchpad scroll speed already match the defaults.

hl.config({
  input = {
    kb_layout = "gb",
    -- Caps Lock is the compose key (Omarchy 4 moved compose to Shift + Caps).
    kb_options = "compose:caps",

    touchpad = {
      natural_scroll = true,

      -- Right-click in the lower-right corner rather than with two fingers.
      clickfinger_behavior = false,

      disable_while_typing = true,

      -- Require a physical click: avoids accidental taps mid-scroll on the
      -- Razer Blade's twitchy touchpad.
      tap_to_click = false,
      tap_and_drag = false,
    },
  },
})
