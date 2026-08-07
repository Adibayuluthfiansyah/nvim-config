return {
  {
    "zei-dot/typos-lsp.nvim",
    enabled = false,
  },
  {
    "neovim/nvim-lspconfig",
    optional = true,
    opts = function(_, opts)
      opts.servers = opts.servers or {}
      opts.servers.typos_lsp = nil
    end,
  },
}
