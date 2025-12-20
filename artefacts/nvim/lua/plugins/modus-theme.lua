local function set_theme_based_on_time()
  local hour = tonumber(os.date("%H"))
  if hour >= 7 and hour < 19 then
    vim.cmd([[ colorscheme modus_operandi ]])
  else
    vim.cmd([[ colorscheme modus_vivendi ]])
  end
end

function Toggle_theme()
  local theme = vim.o.background
  local background
  local command

  vim.o.background = "dark"  -- Sets the background to dark
  vim.o.background = "light" -- Sets the background to light

  if theme == "dark" then
    command = [[ colorscheme modus_vivendi ]]
    background = "light" -- Sets the background to light
  else
    command = [[ colorscheme modus_operandi ]]
    background = "dark" -- Sets the background to dark
  end

  vim.o.background = background

  vim.cmd(command)
end

---@type KeymapUtils
local keymap_utils = require("utils.keymap")

local toggle_keymap = keymap_utils.toggle_keymap()

toggle_keymap({
  { key = "t", command = Toggle_theme, desc = "Toggle theme" },
})

return {
  "miikanissi/modus-themes.nvim",
  priority = 1000,
  config = function()
    set_theme_based_on_time()
  end
}
