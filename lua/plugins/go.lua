return {
  {
    "leoluz/nvim-dap-go",
    optional = true,
    lazy = true,
    config = function(_, opts)
      require("dap-go").setup(opts)
      local dap = require("dap")
      local orig = dap.adapters.go
      if type(orig) == "function" then
        dap.adapters.go = function(callback, client_config)
          orig(function(adapter)
            if type(adapter) == "table" then
              adapter.options = vim.tbl_deep_extend("keep", adapter.options or {}, { max_retries = 28 })
            end
            callback(adapter)
          end, client_config)
        end
      end
    end,
  },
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
