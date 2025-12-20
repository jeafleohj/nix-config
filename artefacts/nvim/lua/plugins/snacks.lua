return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  ---@type snacks.Config
  opts = {
    -- your configuration comes here
    -- or leave it empty to use the default settings
    -- refer to the configuration section below
    -- in
    --
    bigfile = { enabled = true },
    dashboard = { enabled = true },
    explorer = { enabled = true },
    indent = { enabled = true },
    input = { enabled = true },
    picker = { enabled = true },
    notifier = { enabled = true },
    quickfile = { enabled = true },
    scope = { enabled = true },
    scroll = { enabled = true },
    statuscolumn = { enabled = true },
    words = { enabled = true },
  },
  config = function(_, opts)
    local snacks = require("snacks")
    snacks.setup(opts)

    ---@type KeymapUtils
    local keymap_utils = require("utils.keymap")

    local file_maps = keymap_utils.prefix_keymap({
      prefix = "f",
      mode = { "n" },
      desc = "file",
    })

    file_maps({
      { key = "f", command = function() snacks.picker.files() end,       desc = "find files" },
      { key = 'b', command = function() snacks.picker.buffers() end,     desc = "Find buffers", },
      { key = 'd', command = function() snacks.picker.diagnostics() end, desc = "Find diagnostics", },
      { key = 'r', command = function() snacks.picker.recent() end,      desc = "Find recent files" },
      {
        key = "D",
        command = function()
          local buf = vim.api.nvim_get_current_buf()
          local path = vim.api.nvim_buf_get_name(buf)
          if path == "" then
            vim.notify("No file associated with the current buffer", vim.log.levels.WARN)
            return
          end
          local ok, err = os.remove(path)
          if not ok then
            vim.notify("Failed to delete file: " .. err, vim.log.levels.ERROR)
            return
          end
          vim.api.nvim_buf_delete(buf, { force = true })
          vim.notify("Deleted file: " .. path, vim.log.levels.INFO)
        end,
        desc = "Delete current file",
      },
      {
        key = "R",
        command = function()
          local buf = vim.api.nvim_get_current_buf()
          local old_path = vim.api.nvim_buf_get_name(buf)
          if old_path == "" then
            vim.notify("No file associated with the current buffer", vim.log.levels.WARN)
            return
          end
          local new_path = vim.fn.input("Rename file to: ", old_path, "file")
          if new_path == "" or new_path == old_path then
            return
          end
          local ok, err = os.rename(old_path, new_path)
          if not ok then
            vim.notify("Failed to rename file: " .. err, vim.log.levels.ERROR)
            return
          end
          vim.api.nvim_buf_set_name(buf, new_path)
          vim.notify(string.format("Renamed file: %s → %s", old_path, new_path), vim.log.levels.INFO)
        end,
        desc = "Rename current file",
      },
      {
        key = "p",
        command = function()
          local path = vim.fn.expand("%")
          vim.fn.setreg("+", path)
          print("📋 Copied: " .. path)
        end,
        desc = "Copy relative file path"
      }
    })

    local search_maps = keymap_utils.prefix_keymap({
      prefix = "s",
      mode = { "n", "v" },
      desc = "search",
    })

    search_maps({
      { key = '"', command = function() snacks.picker.registers() end,   desc = "Registers" },
      { key = 'a', command = function() snacks.picker.autocmds() end,    desc = "Autocmds" },
      { key = 'b', command = function() snacks.picker.lines() end,       desc = "Buffer lines" },
      { key = 'd', command = function() snacks.picker.diagnostics() end, desc = "Diagnostics" },
      { key = 'h', command = function() snacks.picker.help() end,        desc = "Help pages" },
      { key = 'i', command = function() snacks.picker.icons() end,       desc = "Icons" },
      { key = 'j', command = function() snacks.picker.jumps() end,       desc = "Jumps" },
      { key = 'k', command = function() snacks.picker.keymaps() end,     desc = "Keymaps" },
      { key = 'm', command = function() snacks.picker.marks() end,       desc = "Marks" },
      { key = 's', command = function() snacks.picker.grep() end,        desc = "Grep" },
      { key = 'w', command = function() snacks.picker.grep_word() end,   desc = "Grep word" },
    })
  end
}

-- PERF:  Snippets to config dashboard
-- local snacks = require("snacks")
-- snacks.dashboard.pick("files", { cwd = vim.fn.stdpath('config') })
-- snacks.dashboard.pick("files", { cwd = vim.fn.expand("~/myNixConfig/artefacts/nvim") })
-- snacks.dashboard.pick("files", { cwd = vim.fn.expand("~/myNixConfig/") })
  -- keys = {
  --     { icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
  --     { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
  --     { icon = " ", key = "g", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
  --     { icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
  --     { icon = " ", key = "c", desc = "Config", action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})" },
  --     { icon = " ", key = "s", desc = "Restore Session", section = "session" },
  --     { icon = "󰒲 ", key = "L", desc = "Lazy", action = ":Lazy", enabled = package.loaded.lazy ~= nil },
  --     { icon = " ", key = "q", desc = "Quit", action = ":qa" },
  --   },
