-- Frosted glass from the glassy Starship (#14726): whatever is behind a
-- see-through window or shell surface is blurred. Terminals get the see-through
-- background itself from yavaos-theme-set-glass, which keeps their text crisp.
require("hypr.glass")()

hl.layer_rule({
  match = { namespace = "^(yavaos-bar|yavaos-menu|yavaos-notifications|yavaos-osd|yavaos-polkit|yavaos-reminders|yavaos-clipboard|yavaos-emojis|yavaos-image-selector|yavaos-keyboard-panel|yavaos-network-qr)$" },
  blur = true,
  ignore_alpha = 0.3,
})
