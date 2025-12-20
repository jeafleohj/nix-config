local keymap = vim.keymap

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Quick exit insert mode
keymap.set("i", "jk", "<Esc>", { desc = "Exit insert mode" })

-- delete single character without copying into register
keymap.set("n", "x", '"_x"')

-- increment/decrement numbers
keymap.set("n", "<leader>+", "<C-a>", { desc = "Increment number" })
keymap.set("n", "<leader>-", "<C-x>", { desc = "Decrement number" })


---@type KeymapUtils
local keymap_utils = require("utils.keymap")

-- window management
local window_keymap = keymap_utils.window_keymap()

window_keymap({
  { key = "v", command = "<C-w>v",         desc = "Split window vertically" },
  { key = "h", command = "<C-w>s",         desc = "Split window horizontally" },
  { key = "e", command = "<C-w>=",         desc = "Make splits equal size" },
  { key = "x", command = "<cmd>close<CR>", desc = "Close current split" },
  { key = "H", command = "<C-w>H",         desc = "Move window to far left" },
  { key = "J", command = "<C-w>J",         desc = "Move window to far bottom" },
  { key = "K", command = "<C-w>K",         desc = "Move window to far top" },
  { key = "L", command = "<C-w>L",         desc = "Move window to far right" },
})

local toggle_keymap = keymap_utils.toggle_keymap()

toggle_keymap({
  {
    key = "h",
    command = function()
      vim.v.hlsearch = vim.v.hlsearch ~= 1
      vim.notify("hlsearch: " .. (vim.v.hlsearch == 1 and "on" or "off"))
    end,
    desc = "Toggle hlsearch"
  }
})

-- -- Tab management
-- keymap.set('n', '<Leader>t',  "<Nop>", { desc = "[t]oggle" })

local tab_maps = keymap_utils.tab_keymap()

tab_maps({
  -- { key = "o", command = "<cmd>tabnew<CR>", desc = "Open new tab" },
  { key = "x", command = "<cmd>tabclose<CR>", desc = "Close current tab" },
  { key = "n", command = "<cmd>tabn<CR>",     desc = "Go to next tab" },
  { key = "p", command = "<cmd>tabp<CR>",     desc = "Go to prev tab" },
  -- { key = "f", command = "<cmd>tabnew %<CR>",    desc = "Open current buffer in new tab" },
})
