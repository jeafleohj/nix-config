return {
  "stevearc/conform.nvim",
  event = { "BufWritePre" },
  opts = {
    -- Format Python with Black; other filetypes fall back to LSP if available
    formatters_by_ft = {
      python = { "black" },
    },
    format_on_save = function(bufnr)
      if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
        return
      end
      return { lsp_fallback = true, timeout_ms = 2000 }
    end,
  },
  -- keys = {
  --   {
  --     "<leader>lf",
  --     function()
  --       require("conform").format({ async = true, lsp_fallback = true })
  --     end,
  --     desc = "Format buffer (Conform)",
  --     mode = { "n", "v" },
  --   },
  -- },
}
