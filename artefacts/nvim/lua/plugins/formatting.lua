return {
  "stevearc/conform.nvim",
  event = { "BufWritePre" },
  opts = {
    formatters_by_ft = {
      clojure = { "cljfmt" },
    },
    format_on_save = function(bufnr)
      if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
        return
      end
      if vim.bo[bufnr].filetype == "clojure" then
        if vim.bo[bufnr].modified then
          return { timeout_ms = 2000 }
        end
        return
      end
      return { lsp_fallback = true, timeout_ms = 2000 }
    end,
  },
}
