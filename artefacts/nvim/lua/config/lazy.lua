local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  local result = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
  if vim.v.shell_error ~= 0 and not vim.loop.fs_stat(lazypath) then
    vim.notify(
      ("lazy.nvim bootstrap failed; plugin setup disabled.\n%s"):format(vim.trim(result)),
      vim.log.levels.WARN
    )
    return false
  end
end
vim.opt.rtp:prepend(lazypath)

local ok, lazy = pcall(require, "lazy")
if not ok then
  vim.notify("lazy.nvim is unavailable; plugin setup disabled.", vim.log.levels.WARN)
  return false
end

-- Home Manager deploys the config from the read-only Nix store.
local lockfile = vim.fn.stdpath("state") .. "/lazy-lock.json"
local checkout_dir = vim.fn.expand("~/nix-config/artefacts/nvim")
local checkout_lockfile = checkout_dir .. "/lazy-lock.json"
if vim.fn.filewritable(checkout_lockfile) == 1
  or (not vim.loop.fs_stat(checkout_lockfile) and vim.fn.filewritable(checkout_dir) == 2)
then
  lockfile = checkout_lockfile
end

lazy.setup({
  spec = {
    { import = "plugins" },
  },
  defaults = {
    lazy = false,
    version = false,
  },
  checker = { enabled = false },
  lockfile = lockfile,
  performance = {
    rtp = {
      disabled_plugins = { "gzip", "tarPlugin", "tohtml", "zipPlugin" },
    },
  },
})

return true
