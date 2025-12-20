local o = vim.opt

o.number = true
o.relativenumber = true

-- hide the tabline
vim.o.showtabline = 0

-- tabs & indentation
o.tabstop = 2
o.shiftwidth = 2
o.expandtab = true
o.autoindent = true

-- search
o.ignorecase = true
o.smartcase = true

o.cursorline = true
o.termguicolors = true
o.background = "dark"
o.signcolumn = "yes"

-- splits
o.splitright = true
o.splitbelow = true

-- clipboard
vim.opt.clipboard:append("unnamedplus")

-- diagnostics look
vim.diagnostic.config({
  virtual_text = false,
  float = { source = true, border = "rounded" },
})

