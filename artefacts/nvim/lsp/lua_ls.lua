return {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  root_dir = function(bufnr, on_dir)
    local fname = vim.api.nvim_buf_get_name(bufnr)
    local root = vim.fs.root(fname, {
      "lazy-lock.json",
      ".luarc.json",
      ".luarc.jsonc",
      ".stylua.toml",
      "init.lua",
    }) or vim.fs.root(fname, ".git")

    on_dir(root)
  end,
  root_markers = {
    ".luacheckrc",
    ".luarc.json",
    ".luarc.jsonc",
    ".stylua.toml",
    ".git",
  },
  single_file_support = true,
  log_level = vim.lsp.protocol.MessageType.Warning,
}
