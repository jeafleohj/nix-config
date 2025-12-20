---@type vim.lsp.Config
return {
  cmd = { 'clojure-lsp' },
  filetypes = { 'clojure', 'clojurescript', 'edn' },
  root_markers = {
    'deps.edn', 'project.clj', 'shadow-cljs.edn', 'bb.edn', '.git'
  },
}
