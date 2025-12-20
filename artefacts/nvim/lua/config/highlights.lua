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

vim.api.nvim_create_autocmd("ColorScheme", {
  callback = apply_yaml_links,
})

apply_yaml_links()
