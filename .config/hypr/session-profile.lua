-- Applied last so returning to default restores the selected appearance.
local file = io.open(require("hypr.paths").state_home .. "/yavaos/session.profile")
if not file then return end
local name = file:read("*l")
file:close()

local low_effects = {
  animations = { enabled = false },
  decoration = { blur = { enabled = false }, shadow = { enabled = false } },
}
if name == "development" then
  hl.config({ general = { gaps_in = 2, gaps_out = 4, layout = "dwindle" } })
elseif name == "gaming" then
  low_effects.general = { gaps_in = 0, gaps_out = 0, border_size = 0 }
  low_effects.decoration.rounding = 0
  hl.config(low_effects)
elseif name == "battery" then
  hl.config(low_effects)
elseif name == "presentation" then
  hl.config({
    animations = { enabled = false },
    general = { gaps_in = 6, gaps_out = 12, border_size = 3 },
    cursor = { hide_on_key_press = false },
  })
end
