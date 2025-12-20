-- Configure Neovim's built-in Tree-sitter to use the
-- bundled grammars installed by Home Manager, without plugins.

local uv = vim.uv

local function path_join(a, b)
  if a:sub(-1) == '/' then return a .. b end
  return a .. '/' .. b
end

-- Discover bundle dir from env or default XDG path
local bundle = vim.env.TREE_SITTER_GRAMMARS_DIR
if not bundle or bundle == '' then
  local home = uv.os_homedir() -- or os.getenv('HOME') or '~'
  bundle = path_join(home, '.local/share/tree-sitter/grammars')
end

-- Abort quietly if bundle dir is missing
if vim.fn.isdirectory(bundle) ~= 1 then
  return
end

-- Where Neovim discovers queries on runtimepath
local data = vim.fn.stdpath('data') -- ~/.local/share/nvim
local queries_dir = path_join(path_join(data, 'site'), 'queries')
vim.fn.mkdir(queries_dir, 'p')

local function symlink_force(src, dst)
  -- Remove any existing path and ensure parent exists
  local st = uv.fs_lstat(dst)
  if st then
    if st.type == 'link' or st.type == 'file' then
      uv.fs_unlink(dst)
    else
      -- Do not clobber an existing directory of user queries
      return
    end
  end
  vim.fn.mkdir(vim.fn.fnamemodify(dst, ':h'), 'p')
  local ok = uv.fs_symlink(src, dst)
  if not ok then
    vim.fn.system({ 'ln', '-snf', src, dst })
  end
end

local function path_starts_with(path, prefix)
  return path and prefix and path:sub(1, #prefix) == prefix
end

-- Always prefer plugin-provided queries over bundled ones for Neovim
local prefer_plugin_queries = true

local function file_size(p)
  if not p then return nil end
  local st = uv.fs_stat(p)
  if st and st.type == 'file' then return st.size end
  return nil
end

local function plugin_query(lang)
  -- Find first query provided by plugins (anything not under our bundle dir)
  local files = vim.api.nvim_get_runtime_file('queries/' .. lang .. '/highlights.scm', false)
  if not files then return nil end
  for _, f in ipairs(files) do
    if not path_starts_with(f, queries_dir) then
      return f
    end
  end
  return nil
end

local parser = path_join(path, 'parser')
if vim.fn.filereadable(parser) == 1 then
  local success, err = pcall(vim.treesitter.language.add, lang, { path = parser })
  if not success then
    vim.notify('Failed to load parser for ' .. lang .. ': ' .. tostring(err), vim.log.levels.WARN)
  end
  table.insert(langs, lang)
end

-- Register parsers and expose queries
local langs = {}

local function ensure_queries(lang, bundle_qdir)
  local dst = path_join(queries_dir, lang)
  local preferred = prefer_plugin_queries and plugin_query(lang) or nil
  if preferred and (file_size(preferred) or 0) > 0 then
    if uv.fs_readlink(dst) then uv.fs_unlink(dst) end
    return
  end
  if not bundle_qdir or vim.fn.isdirectory(bundle_qdir) ~= 1 then return end
  symlink_force(bundle_qdir, dst)
end

for _, path in ipairs(vim.fn.glob(bundle .. '/*', 1, 1)) do
  if vim.fn.isdirectory(path) == 1 then
    local lang = vim.fn.fnamemodify(path, ':t')
    local parser = path_join(path, 'parser')
    if vim.fn.filereadable(parser) == 1 then
      pcall(vim.treesitter.language.add, lang, { path = parser })
      table.insert(langs, lang)
    end
    local qsrc = path_join(path, 'queries')
    ensure_queries(lang, qsrc)
  end
end

-- Bundled grammars (see modules/shared/dev/tree-sitter.nix):
-- bash, clojure, css, dockerfile, go, gomod, haskell, html, javascript,
-- just, lua, make, markdown, nix, python, regex, rust, sql, toml, tsx,
-- typescript, yaml
-- Common filetype aliases → parser language
-- Ensure TSX is used for typescriptreact buffers
pcall(vim.treesitter.language.register, 'tsx', 'typescriptreact')
-- EDN files share Clojure grammar
pcall(vim.treesitter.language.register, 'clojure', 'edn')
-- ClojureScript also maps to clojure parser
pcall(vim.treesitter.language.register, 'clojure', 'clojurescript')
-- Literate Haskell uses the Haskell parser
pcall(vim.treesitter.language.register, 'haskell', 'lhaskell')
-- Docker Compose files reuse the YAML parser
pcall(vim.treesitter.language.register, 'yaml', 'yaml.docker-compose')
pcall(vim.treesitter.language.register, 'yaml', 'yaml')
pcall(vim.treesitter.language.register, 'go', 'go')
pcall(vim.treesitter.language.register, 'gomod', 'gomod')
pcall(vim.treesitter.language.register, 'nix', 'nix')

-- Autostart Tree-sitter highlight for discovered languages
local ftset = {}
for _, l in ipairs(langs) do ftset[l] = true end

vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufNewFile' }, {
  callback = function(args)
    -- Always try to start Treesitter; it will attach if available
    pcall(vim.treesitter.start, args.buf)
  end,
})

-- After Lazy finishes loading plugins (predicates/queries), ensure TS attaches
vim.api.nvim_create_autocmd('User', {
  pattern = 'VeryLazy',
  callback = function()
    -- Re-evaluate queries precedence after plugins land on runtimepath
    for _, lang in ipairs(langs) do
      local qsrc = path_join(path_join(bundle, lang), 'queries')
      ensure_queries(lang, qsrc)
    end
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_loaded(buf) then
        pcall(vim.treesitter.start, buf)
      end
    end
  end,
})
