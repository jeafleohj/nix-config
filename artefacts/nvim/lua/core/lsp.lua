local enabled_servers = {
  "bashls",
  "clojure_lsp",
  "docker_language_server",
  "gopls",
  "hls",
  "jsonls",
  "just",
  "lua_ls",
  "nil_ls",
  "pyright",
  "ruff",
  "tinymist",
  "tombi",
  "ts_ls",
  "vtsls",
  "vue_ls",
  "yaml_ls",
}

vim.lsp.log.set_level(vim.log.levels.WARN)

local function enable_lsp_configs()
  local capabilities = vim.lsp.protocol.make_client_capabilities()
  local ok, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
  if ok then
    capabilities = cmp_nvim_lsp.default_capabilities(capabilities)
  end

  vim.lsp.config("*", {
    capabilities = capabilities,
  })

  vim.lsp.enable(enabled_servers)

  -- Diagnostics styling
  vim.diagnostic.config({
    -- underline = true,
    -- update_in_insert = false,
    -- severity_sort = true,
    -- float = { border = "rounded", source = true },
    -- virtual_text = true,
    underline = true,
    update_in_insert = false,
    severity_sort = true,
    float = {
      border = "rounded",
      source = true,
    },
    signs = {
      text = {
        [vim.diagnostic.severity.ERROR] = "󰅙",
        [vim.diagnostic.severity.WARN] = "",
        [vim.diagnostic.severity.INFO] = "󰋼",
        [vim.diagnostic.severity.HINT] = "󰌵",
      },
      numhl = {
        [vim.diagnostic.severity.ERROR] = "ErrorMsg",
        [vim.diagnostic.severity.WARN] = "WarningMsg",

      }
    }
  })
end

if vim.g.lazy_did_setup == 1 or vim.g.lazy_did_setup == true then
  enable_lsp_configs()
else
  vim.api.nvim_create_autocmd("User", {
    pattern = "LazyDone",
    once = true,
    callback = enable_lsp_configs,
  })
end

vim.api.nvim_create_autocmd("LspAttach", {

  group = vim.api.nvim_create_augroup("UserLspConfig", {}),

  callback = function(event)
    local modes = { "n", "v" }

    ---@type KeymapUtils
    local keymap_utils = require("utils.keymap")

    local lsp_keymap = keymap_utils.prefix_keymap({
      desc = "LSP",
      mode = modes,
      prefix = "l",
      buffer = event.buf,
    })
    vim.keymap.set(modes, "<leader>d", vim.diagnostic.open_float, { buffer = event.buf, desc = "Diagnostic" })

    local snacks = require("snacks")

    lsp_keymap({
      { key = "l", command = vim.lsp.buf.hover,                                   desc = "Code Hover Documentation" },
      { key = "d", command = vim.lsp.buf.definition,                              desc = "Code Goto Definition" },
      { key = "D", command = vim.lsp.buf.declaration,                             desc = "Code Goto Declaration" },
      { key = "a", command = vim.lsp.buf.code_action,                             desc = "Code Actions" },
      { key = "R", command = vim.lsp.buf.rename,                                  desc = "Code Rename" },
      { key = "r", command = function() snacks.picker.lsp_references() end,       desc = "Code Goto References" },
      { key = "i", command = function() snacks.picker.lsp_implementations() end,  desc = "Code Goto implementations" },
      { key = "t", command = function() snacks.picker.lsp_type_definitions() end, desc = "Code Goto type definitions" },
      { key = "f", command = function() vim.lsp.buf.format({ async = true }) end, desc = "Code Format" },
    })
  end,
})

vim.api.nvim_create_autocmd("BufDelete", {
  group = vim.api.nvim_create_augroup("AutoStopIdleLSps", {}),
  callback = function()
    for _, client in ipairs(vim.lsp.get_clients()) do
      if vim.tbl_isempty(client.attached_buffers) then
        client:stop()
      end
    end
  end
})

vim.api.nvim_create_user_command("LspStop", function(opts)
  local target = opts.args
  local force = opts.bang -- Use :LspStop! to force stop even if clients have attached buffers
  local filter = {}
  if target ~= "" then
    local maybe_id = tonumber(target)
    if maybe_id then
      filter.id = maybe_id
    else
      filter.name = target
    end
  end
  local stopped = {}
  for _, client in ipairs(vim.lsp.get_clients(filter)) do
    local is_attached = not vim.tbl_isempty(client.attached_buffers)
    if force or not is_attached then
      client:stop(force)
      table.insert(stopped, ("%s (id %d)"):format(client.name, client.id))
    end
  end
  if #stopped == 0 then
    local msg = target ~= "" and ("Not found LSP clients for %s"):format(target)
        or "There are no LSP clients to stop"
    vim.notify(msg, vim.log.levels.INFO)
  else
    vim.notify(("Stopped: %s"):format(table.concat(stopped, ", ")))
  end
end, {
  nargs = "?",
  bang = true,
  complete = function()
    return vim.tbl_map(function(client)
      return client.name
    end, vim.lsp.get_clients())
  end
})

vim.api.nvim_create_user_command("LspLog", function()
  local logfile = vim.lsp.log.get_filename()
  if logfile and logfile ~= "" then
    vim.cmd.edit(vim.fn.fnameescape(logfile))
    vim.notify(("Opened LSP log: %s"):format(logfile), vim.log.levels.INFO)
  else
    vim.notify("LSP log file not found", vim.log.levels.WARN)
  end
end, {})

vim.api.nvim_create_user_command("LspInfo", function()
  local bufnr = vim.api.nvim_get_current_buf()
  local bufname = vim.api.nvim_buf_get_name(bufnr)
  local clients = vim.lsp.get_clients({ bufnr = bufnr })
  local lines = {}

  table.insert(lines, ("Buffer: %s"):format(bufname ~= "" and bufname or "<no name>"))
  if #clients == 0 then
    table.insert(lines, "No LSP clients attached to this buffer.")
  else
    table.insert(lines, "Attached clients:")
    for _, client in ipairs(clients) do
      local root = client.root_dir or "<unknown root>"
      local version = client.server_info and client.server_info.version or "<unknown>"
      table.insert(lines, ("- %s (id=%d, version=%s) root=%s"):format(client.name, client.id, version, root))
    end
  end

  local running = vim.lsp.get_clients()
  local running_names = vim.tbl_map(function(c)
    return c.name
  end, running)
  local not_running = vim.tbl_filter(function(name)
    return not vim.tbl_contains(running_names, name)
  end, enabled_servers)

  table.insert(lines, "")
  table.insert(lines, "Configured servers (from core.lsp):")
  table.insert(lines, ("Running: %s"):format(#running > 0 and table.concat(running_names, ", ") or "<none>"))
  table.insert(lines, ("Not running: %s"):format(#not_running > 0 and table.concat(not_running, ", ") or "<none>"))

  vim.notify(table.concat(lines, "\n"), vim.log.levels.INFO)
end, {})
