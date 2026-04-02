return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    lazy = false,
    priority = 900,
    opts = {
      ensure_installed = {
        "bash",
        "clojure",
        "css",
        "dockerfile",
        "go",
        "gomod",
        "haskell",
        "html",
        "javascript",
        "jsdoc",
        "json",
        "jsonc",
        "just",
        "lua",
        "make",
        "markdown",
        "markdown_inline",
        "nix",
        "python",
        "regex",
        "rust",
        "rust",
        "sql",
        "toml",
        "tsx",
        "typescript",
        "vim",
        "vimdoc",
        "yaml",
      },
      auto_install = false,
      sync_install = false,
      highlight = {
        enable = true,
      },
      indent = {
        enable = true,
      },
    },
    config = function(_, opts)
      local ok, configs = pcall(require, "nvim-treesitter.configs")
      if not ok then
        return
      end

      configs.setup(opts)

      pcall(vim.treesitter.language.register, "tsx", "typescriptreact")
      pcall(vim.treesitter.language.register, "clojure", "edn")
      pcall(vim.treesitter.language.register, "clojure", "clojurescript")
      pcall(vim.treesitter.language.register, "haskell", "lhaskell")
      pcall(vim.treesitter.language.register, "yaml", "yaml.docker-compose")
    end,
  },
}
