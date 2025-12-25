local wezterm = require("wezterm")

local config = wezterm.config_builder()

config.color_scheme = "Builtin Solarized Dark"
config.font = wezterm.font("JetBrainsMono Nerd Font")
config.font_size = 14.0
config.enable_tab_bar = false
config.hide_tab_bar_if_only_one_tab = true
-- config.window_decorations = "RESIZE"
config.color_scheme = "#ffffff"

-- timeout_milliseconds defaults to 1000 and can be omitted
config.leader = { key = 'p', mods = 'CMD', timeout_milliseconds = 1000 }

config.automatically_reload_config = true

-- local function toggle_maximize(window, pane)
--   if window:get_dimensions().is_full_screen then
--     window:restore()
--   else
--     window:maximize()
--   end
-- end
--
-- wezterm.on('toggle-maximize', toggle_maximize)

config.keys = {
  {
    key = 'h',
    mods = 'LEADER|SHIFT',
    action = wezterm.action.SplitHorizontal { domain = 'CurrentPaneDomain' },
  },
  {
    key = 'v',
    mods = 'LEADER|SHIFT',
    action = wezterm.action.SplitVertical { domain = 'CurrentPaneDomain' },
  },
  {
    key = 'z',
    mods = 'CTRL',
    action = wezterm.action.TogglePaneZoomState,
  },

  { key = 'h', mods = 'LEADER', action = wezterm.action.ActivatePaneDirection 'Left' },
  { key = 'j', mods = 'LEADER', action = wezterm.action.ActivatePaneDirection 'Down' },
  { key = 'k', mods = 'LEADER', action = wezterm.action.ActivatePaneDirection 'Up' },
  { key = 'l', mods = 'LEADER', action = wezterm.action.ActivatePaneDirection 'Right' },
  -- {
  --   key = 'f',
  --   mods = 'LEADER',
  --   action = wezterm.action.EmitEvent 'toggle-maximize',
  -- },

  { key = 'n', mods = 'LEADER', action = wezterm.action.ActivateTabRelative(1) },
  { key = 'p', mods = 'LEADER', action = wezterm.action.ActivateTabRelative(-1) },
  -- -- Send "CTRL-A" to the terminal when pressing CTRL-A, CTRL-A
  -- {
  --   key = 'a',
  --   mods = 'LEADER|CTRL',
  --   action = wezterm.action.SendKey { key = 'a', mods = 'CTRL' },
  -- },
  {
    key = 'r',
    mods = 'CMD|SHIFT',
    action = wezterm.action.ReloadConfiguration,
  },

}

-- config.keys = {
--   -- Turn off the default CMD-m Hide action, allowing CMD-m to
--   -- be potentially recognized and handled by the tab
--   {
--     key = 'm',
--     mods = 'CMD',
--     action = wezterm.action.DisableDefaultAssignment,
--   },
-- }

return config
