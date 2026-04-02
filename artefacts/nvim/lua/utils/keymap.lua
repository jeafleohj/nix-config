---@class KeymapUtils
---@field prefix_keymap fun(opts: AnnotationPrefixKeymapOpts): fun(maps: PrefixKeymapBind[]|PrefixKeymapBind)
---@field window_keymap fun(opts?: AnnotationPrefixKeymapOpts): fun(maps: PrefixKeymapBind[]|PrefixKeymapBind)
---@field buffer_keymap fun(opts?: AnnotationPrefixKeymapOpts): fun(maps: PrefixKeymapBind[]|PrefixKeymapBind)
---@field toggle_keymap fun(opts?: AnnotationPrefixKeymapOpts): fun(maps: PrefixKeymapBind[]|PrefixKeymapBind)
---@field tab_keymap fun(opts?: AnnotationPrefixKeymapOpts): fun(maps: PrefixKeymapBind[]|PrefixKeymapBind)
local M = {}

---@class PrefixKeymapBind
---@field key string                     -- Suffix after the prefix (e.g. "t")
---@field command string|function        -- RHS: command or Lua callback
---@field desc? string                   -- Description for :WhichKey / :map
---@field opts? table                    -- Extra options for this binding

---@class AnnotationPrefixKeymapOpts
---@field mode? string|string[]          -- "n" by default; accepts multiple modes
---@field prefix string                  -- e.g. "T"
---@field desc? string                   -- Description for the prefix group
---@field buffer? integer                -- If provided, makes the mappings buffer-local
---@field base_opts? table               -- Base opts for all mappings (silent, noremap, etc.)

---Creates a keymap “builder” under <leader><prefix> and returns
---a function to register multiple keybinds under that prefix.
---@param opts AnnotationPrefixKeymapOpts
---@return fun(maps: PrefixKeymapBind[]|PrefixKeymapBind): any
function M.prefix_keymap(opts)
  opts = opts or {}
  local km = vim.keymap

  vim.validate("prefix", opts.prefix, "string")

  vim.validate("mode", opts.mode, function(m)
      if m == nil or type(m) == "string" then
        return true
      end
      if type(m) ~= "table" then return false end
      return vim.iter(m):all(function(v)
        return type(v) == "string"
      end)
    end,
    "string|string[]|nil"
  )

  vim.validate("desc", opts.desc, function(d)
      return d == nil or type(d) == "string"
    end,
    "string|nil"
  )

  vim.validate("buffer", opts.buffer, function(b)
      return b == nil or type(b) == "number"
    end,
    "integer|nil"
  )

  vim.validate("base_opts", opts.base_opts, function(o)
      return o == nil or type(o) == "table"
    end,
    "table|nil"
  )

  local leader = vim.g.mapleader or "\\"
  local prefix = opts.prefix
  local modes  = opts.mode or "n"
  local base   = vim.tbl_extend("force", { silent = true, noremap = true, nowait = false }, opts.base_opts or {})

  -- Helper to set keymaps, merging base options and buffer-local if needed
  local function set(lhs, rhs, o)
    o = vim.tbl_extend("force", {}, base, o or {})
    if opts.buffer then o.buffer = opts.buffer end
    km.set(modes, lhs, rhs, o)
  end

  -- Register the prefix group for which-key or help
  set(leader .. prefix, "<Nop>", { desc = opts.desc or ("Group: " .. prefix) })

  ---Applies one or multiple mappings under the configured prefix
  ---@param maps PrefixKeymapBind[]|PrefixKeymapBind
  local function apply(maps)
    if maps == nil then return apply end
    -- Allow single mapping or list
    if maps.key and maps.command then maps = { maps } end

    vim.validate("maps", maps, "table")

    for _, m in ipairs(maps) do
      vim.validate("key", m.key, "string")
      vim.validate("command", m.command, function(c)
        return type(c) == "string" or type(c) == "function"
      end, "string|function")
      vim.validate("desc", m.desc, function(d)
        return d == nil or type(d) == "string"
      end, "string|nil")
      vim.validate("opts", m.opts, function(o)
        return o == nil or type(o) == "table"
      end, "table|nil")
      local lhs = leader .. prefix .. m.key
      set(lhs, m.command, vim.tbl_extend("keep", { desc = m.desc }, m.opts or {}))
    end
    return apply -- allows chaining
  end

  return apply
end

local defaults = {
  window = { prefix = "w", desc = "window", mode = { "n", "v" } },
  toggle = { prefix = "t", desc = "toggle", mode = { "n", "v" } },
  buffer = { prefix = "b", desc = "buffer", mode = { "n", "v" } },
  file = { prefix = "f", desc = "file", mode = { "n", "v" } },
  tab = { prefix = "T", desc = "tab", mode = { "n", "v" } },
}

local function preset(name, extra_opts)
  local opts = vim.tbl_extend("force", {}, defaults[name], extra_opts or {})
  return M.prefix_keymap(opts)
end

function M.window_keymap(opts) return preset("window", opts) end

function M.buffer_keymap(opts) return preset("buffer", opts) end

function M.toggle_keymap(opts) return preset("toggle", opts) end

return M
