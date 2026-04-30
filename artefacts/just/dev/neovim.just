# Lazy.nvim: sync plugins (install/remove/update)
[group('neovim')]
lazy-sync:
    nvim --headless '+Lazy! sync' +qa

# Lazy.nvim: update plugins
[group('neovim')]
lazy-update:
    nvim --headless '+Lazy! update' +qa
