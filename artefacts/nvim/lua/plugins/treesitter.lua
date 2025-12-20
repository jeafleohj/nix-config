return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    -- Do not call configs.setup: we use built-in start()
    -- We want its runtime queries and predicate handlers only.
    lazy = false,
    priority = 900,
    init = function(plugin)
      -- Main branch ships runtime files under /runtime; make sure Neovim sees them.
      local rt = plugin.dir .. "/runtime"
      if vim.fn.isdirectory(rt) == 1 then
        vim.opt.runtimepath:append(rt)
      end
    end,
  },
}
