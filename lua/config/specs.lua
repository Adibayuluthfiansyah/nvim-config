-- Import repository-owned specs without traversing Omarchy's theme symlink.
return {
  { import = "plugins.all-themes" },
  { import = "plugins.animations" },
  { import = "plugins.colorscheme" },
  { import = "plugins.dashboard" },
  { import = "plugins.disable-news-alert" },
  { import = "plugins.editor-ux" },
  { import = "plugins.git" },
  { import = "plugins.go" },
  { import = "plugins.lualine" },
  { import = "plugins.markdownlint" },
  { import = "plugins.rich-content" },
  { import = "plugins.shell" },
  { import = "plugins.tmux-navigator" },
  { import = "plugins.typos-lsp" },
  { import = "plugins.ui" },
  {
    "mfussenegger/nvim-dap",
    optional = true,
    opts = function()
      -- CodeLLDB listens on IPv4 even when localhost resolves to IPv6 first.
      local adapter = require("dap").adapters.codelldb
      if type(adapter) == "table" then
        if adapter.host == "localhost" then
          adapter.host = "127.0.0.1"
        end
        adapter.options = vim.tbl_deep_extend("keep", adapter.options or {}, { max_retries = 28 })
      end
    end,
  },
  {
    "jay-babu/mason-nvim-dap.nvim",
    optional = true,
    opts = {
      handlers = {
        codelldb = function(config)
          config.adapters.host = "127.0.0.1"
          config.adapters.options = vim.tbl_deep_extend("keep", config.adapters.options or {}, { max_retries = 28 })
          require("mason-nvim-dap").default_setup(config)
        end,
        delve = function(config)
          config.adapters.options = vim.tbl_deep_extend(
            "keep",
            config.adapters.options or {},
            { initialize_timeout_sec = 20, max_retries = 28 }
          )
          require("mason-nvim-dap").default_setup(config)
        end,
      },
    },
  },
  {
    "windwp/nvim-ts-autotag",
    optional = true,
    event = function()
      return {}
    end,
    ft = { "html", "javascriptreact", "typescriptreact", "svelte", "vue", "xml", "php", "markdown" },
  },
  -- Keep account sign-in an explicit action for fresh installs.
  { "zbirenbaum/copilot.lua", event = "InsertEnter", cmd = "Copilot", build = false },
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      -- Rust and clangd both request codelldb. Mason rejects the second install.
      opts.ensure_installed = vim.iter(opts.ensure_installed or {}):unique():totable()
    end,
  },
}
