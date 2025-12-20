---@type vim.lsp.Config
return {
  -- hls wrapper picks the right ghc version
  cmd = { 'haskell-language-server-wrapper', '--lsp' },
  filetypes = { 'haskell', 'lhaskell' },
  root_markers = {
    'hie.yaml', 'stack.yaml', 'cabal.project', '.git'
  },
}

