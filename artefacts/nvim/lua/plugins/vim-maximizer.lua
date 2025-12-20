return {
  "szw/vim-maximizer",
  init = function()
    vim.g.maximizer_set_default_mapping = 0
  end,
  cmd = "MaximizerToggle",
  keys = {
    {
      "<leader>wm",
      function()
        require("lazy").load({ plugins = { "vim-maximizer" } })
        vim.cmd("MaximizerToggle")
      end,
      desc = "Maximize/minimize a split",
    },
  },
}
