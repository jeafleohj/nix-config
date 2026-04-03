local function apply_yaml_links()
  local links = {
    ["@property.yaml"] = "Label",
    ["@string.yaml"] = "String",
    ["@number.yaml"] = "Number",
    ["@boolean.yaml"] = "Boolean",
    ["@type.yaml"] = "Type",
    ["@label.yaml"] = "Constant",
    ["@punctuation.special.yaml"] = "Special",
  }

  for group, target in pairs(links) do
    vim.api.nvim_set_hl(0, group, { link = target })
  end
end

local function inherit_with_opts(from, opts)
  local base = vim.api.nvim_get_hl(0, { name = from, link = false })
  vim.api.nvim_set_hl(0, opts.name, vim.tbl_extend("force", base, opts.override or {}))
end

local function apply_toml_links()
  inherit_with_opts("Type", {
    name = "@label.toml",
    override = { bold = true },
  })
  vim.api.nvim_set_hl(0, "@property.toml", { link = "Keyword" })
  vim.api.nvim_set_hl(0, "@string.toml", { link = "String" })
  vim.api.nvim_set_hl(0, "@punctuation.delimiter.toml", { link = "Delimiter" })
  vim.api.nvim_set_hl(0, "@punctuation.bracket.toml", { link = "Delimiter" })
  inherit_with_opts("Type", {
    name = "@lsp.type.table.toml",
    override = { bold = true },
  })
end

vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function()
    apply_yaml_links()
    apply_toml_links()
  end,
})

apply_yaml_links()
apply_toml_links()
