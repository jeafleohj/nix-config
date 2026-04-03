return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    lazy = false,
    priority = 900,
    opts = {
      install_dir = vim.fn.stdpath("data") .. "/site",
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
        "just",
        "lua",
        "make",
        "markdown",
        "markdown_inline",
        "nix",
        "python",
        "regex",
        "rust",
        "sql",
        "toml",
        "tsx",
        "typescript",
        "vim",
        "vimdoc",
        "yaml",
      },
    },
    config = function(_, opts)
      local ok, treesitter = pcall(require, "nvim-treesitter")
      if not ok then
        return
      end

      treesitter.setup({
        install_dir = opts.install_dir,
      })

      local installed = treesitter.get_installed("parsers")
      local missing = vim.tbl_filter(function(lang)
        return not vim.list_contains(installed, lang)
      end, opts.ensure_installed)

      if #missing > 0 then
        treesitter.install(missing, { summary = true })
      end

      pcall(vim.treesitter.language.register, "tsx", "typescriptreact")
      pcall(vim.treesitter.language.register, "clojure", "edn")
      pcall(vim.treesitter.language.register, "clojure", "clojurescript")
      pcall(vim.treesitter.language.register, "haskell", "lhaskell")
      pcall(vim.treesitter.language.register, "yaml", "yaml.docker-compose")

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("NvimTreesitterStart", { clear = true }),
        callback = function(event)
          pcall(vim.treesitter.start, event.buf)
        end,
      })
    end,
  },
}
