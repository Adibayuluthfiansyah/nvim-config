return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        gopls = {
          settings = {
            gopls = {
              hints = {},
              analyses = {
                unusedparams = false,
              },
            },
          },
        },
      },
    },
  },
}
