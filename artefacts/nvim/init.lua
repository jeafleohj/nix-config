-- Minimal Lazy.nvim setup with file explorer, theme, and Lua LSP

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Load basic options and keymaps first
pcall(require, "config.options")
pcall(require, "config.keymaps")
pcall(require, "config.filetypes")
-- PERF: Temporary YAML highlight overrides until Modus theme exposes richer defaults.
pcall(require, "config.highlights")
pcall(require, "config.filetypes")

-- Bootstrap Lazy and load plugins early (predicates/queries for TS)
require("config.lazy")

-- Enable LSP as in nvim-config-master style (Neovim 0.11)
pcall(require, "core.lsp")

-- Use bundled Tree-sitter grammars (no plugin dependency)
pcall(require, "core.treesitter_bundle")


-- Helpers

-- Utility function to get the current filename without extension (lowercased)
local function get_filename_without_extension()
  return vim.fn.expand("%:t:r"):lower()
end

-- Enum-like table for case types
local CaseType = {
  PASCAL = "pascal",
  CAMEL = "camel"
}

--- Converts a string to PascalCase or camelCase.
--- @param case_type "pascal" | "camel" Type of case conversion.
--- @param get_string_fn fun(): string Function that provides the string to transform.
local function convert_to_pascal_or_camel_case(get_string_fn, case_type)
  return function()
    local input_string = get_string_fn()
    local first_letter_transform = (case_type == CaseType.PASCAL) and string.upper or string.lower

    local transformed_string = input_string
        :gsub("[-_.](%l)", function(letter) return letter:upper() end)
        :gsub("^%l", first_letter_transform)

    vim.api.nvim_put({ transformed_string }, "", false, true)
  end
end

local function get_string_from_visual()
  local start_pos = vim.fn.getpos("'<")
  local end_pos = vim.fn.getpos("'>")
  local bufnr = 0
  local lines = vim.api.nvim_buf_get_text(
    bufnr,
    start_pos[2] - 1, start_pos[3] - 1,
    end_pos[2] - 1, end_pos[3],
    vim.empty_dict()
  )

  return lines
end

get_string_from_visual()

-- Key mappings for case conversion
vim.keymap.set("v", "<leader>mfc", convert_to_pascal_or_camel_case(get_filename_without_extension, CaseType.CAMEL),
  { desc = "Convert filename to camelCase and insert" })
vim.keymap.set("v", "<leader>mfp", convert_to_pascal_or_camel_case(get_filename_without_extension, CaseType.PASCAL),
  { desc = "Convert filename to PascalCase and insert" })

local function get_and_delete_current_word()
  local word = vim.fn.expand("<cword>")
  if word ~= "" then
    vim.cmd("normal! viw\"_d")
  end
  return word
end

-- FIX: On macros doesnt work
-- total_amount_collected: number,
vim.keymap.set("n", "<leader>mwc", convert_to_pascal_or_camel_case(get_and_delete_current_word, CaseType.CAMEL),
  { desc = "Convert filename to camelCase and insert" })
vim.keymap.set("n", "<leader>mwp", convert_to_pascal_or_camel_case(get_and_delete_current_word, CaseType.PASCAL),
  { desc = "Convert filename to PascalCase and insert" })
