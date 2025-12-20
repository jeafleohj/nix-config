return {
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    init = function()
      -- Disable netrw to avoid conflicts
      vim.g.loaded_netrw = 1
      vim.g.loaded_netrwPlugin = 1
    end,
    opts = {
      disable_netrw = true,
      hijack_netrw = true,
      view = { width = 32 },
      renderer = { group_empty = true },
      filters = { dotfiles = false },
    },
    config = function(_, opts)
      require("nvim-tree").setup(opts)

      ---@type KeymapUtils
      local keymap_utils = require("utils.keymap")

      local toggle_keymap = keymap_utils.toggle_keymap()

      toggle_keymap({
        { key = "e", command = "<cmd>NvimTreeToggle<CR>", desc = "Toggle explorer" },
      })
    end,
  },
}
