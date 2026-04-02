---@type vim.lsp.Config
return {
  cmd = { 'clojure-lsp' },
  filetypes = { 'clojure' },
  root_markers = {
    'deps.edn', 'project.clj', 'shadow-cljs.edn', 'bb.edn', '.git'
  },
}
