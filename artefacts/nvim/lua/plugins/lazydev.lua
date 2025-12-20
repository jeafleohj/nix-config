return {
  "folke/lazydev.nvim",
  ft = "lua",
  opts = {
    -- See the configuration section for more details
    -- Load luvit types when the `vim.uv` word is found
    library = {
      { path = "${3rd}/luv/library",  words = { "vim%.uv" } },
    },
  }
}
