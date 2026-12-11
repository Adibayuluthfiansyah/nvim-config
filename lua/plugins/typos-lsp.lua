return {
  {
    "zei-dot/typos-lsp.nvim",
    enabled = false,
  },
  {
    "neovim/nvim-lspconfig",
    optional = true,
    opts = { servers = { typos_lsp = { enabled = false } } },
  },
}
