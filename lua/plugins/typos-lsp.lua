return {
  {
    "neovim/nvim-lspconfig",
    optional = true,
    opts = { servers = { typos_lsp = { enabled = false } } },
  },
}
