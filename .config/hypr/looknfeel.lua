-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/

-- Generated alongside shell.toml. Older installations keep their geometry.
local path = (os.getenv("XDG_CONFIG_HOME") or os.getenv("HOME") .. "/.config")
    .. "/yavaos/current/theme/appearance.lua"
local load_preset = loadfile(path)
local preset = load_preset and load_preset() or {}
local speed = (preset.motion_ms or 180) / 100

local active_border_color = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 }
local inactive_border_color = "rgba(595959aa)"

hl.config({
  general = {
    gaps_in = preset.gaps_in or 3,
    gaps_out = preset.gaps_out or 6,
    border_size = preset.border_size or 1,

    col = {
      active_border = active_border_color,
      inactive_border = inactive_border_color,
    },

    resize_on_border = true,
    extend_border_grab_area = 8,
    hover_icon_on_border = true,
    allow_tearing = false,
    layout = "dwindle",
  },

  decoration = {
    rounding = preset.rounding or 8,

    shadow = {
      enabled = preset.shadow or false,
      range = 14,
      render_power = 3,
      color = "rgba(00000040)",
    },

    blur = {
      enabled = false,
    },
  },

  group = {
    col = {
      border_active = active_border_color,
      border_inactive = inactive_border_color,
    },

    groupbar = {
      font_size = 12,
      font_family = "monospace",
      font_weight_active = "ultraheavy",
      font_weight_inactive = "normal",
      indicator_height = 1,
      indicator_gap = 0,
      rounding = 3,
      height = 22,
      gaps_in = 0,
      gaps_out = 0,
      keep_upper_gap = false,
      text_color = "rgb(ffffff)",
      text_color_inactive = "rgba(ffffff90)",
      col = {
        active = "rgba(00000040)",
        inactive = "rgba(00000020)",
      },
      gradients = true,
      gradient_rounding = 3,
      gradient_round_only_edges = false,
      blur = true,
    },
  },

  animations = {
    enabled = true,
  },
})

if preset.blur then
  require("hypr.glass")()
  hl.layer_rule({
    match = { namespace = "^(yavaos-bar|yavaos-keyboard-panel|yavaos-menu|yavaos-notifications|yavaos-clipboard|yavaos-emojis|yavaos-osd)$" },
    blur = true,
    ignore_alpha = 0.3,
  })
end

-- Default animations, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1.0 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

hl.animation({ leaf = "global", enabled = true, speed = speed, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = speed * 0.9, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = speed, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = speed, bezier = "easeOutQuint", style = "popin 96%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = speed * 0.75, bezier = "linear", style = "popin 97%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = speed * 0.85, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = speed * 0.7, bezier = "almostLinear" })
hl.animation({ leaf = "fade", enabled = true, speed = speed * 0.9, bezier = "quick" })
hl.animation({ leaf = "fadeSwitch", enabled = false })
hl.animation({ leaf = "layers", enabled = true, speed = speed, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = speed, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = speed * 0.75, bezier = "linear", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = speed * 0.85, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = speed * 0.7, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = speed, bezier = "easeOutQuint", style = "slide 12%" })

hl.config({
  dwindle = {
    preserve_split = true,
    force_split = 2,
  },

  scrolling = {
    column_width = 0.49,
  },

  master = {
    new_status = "master",
  },

  misc = {
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
    background_color = "rgb(000000)",
    disable_scale_notification = true,
    focus_on_activate = true,
    anr_missed_pings = 3,
    on_focus_under_fullscreen = 1,
    initial_workspace_tracking = 0,
    -- Let a fresh shell re-acquire the session lock after the lock client
    -- died, so yavaos-restart-shell can recover the LOCK failsafe.
    allow_session_lock_restore = true,
  },

  cursor = {
    hide_on_key_press = true,
    warp_on_change_workspace = 1,
  },

  binds = {
    hide_special_on_workspace_change = true,
  },
})
