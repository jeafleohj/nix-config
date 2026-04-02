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

lazy.setup({
  spec = {
    { import = "plugins" },
  },
  defaults = {
    lazy = false,
    version = false,
  },
  checker = { enabled = false },
  -- Write lockfile to a writable location (config is read-only under Home Manager)
  lockfile = vim.fn.stdpath("state") .. "/lazy-lock.json",
  performance = {
    rtp = {
      disabled_plugins = { "gzip", "tarPlugin", "tohtml", "zipPlugin" },
    },
  },
})

return true
