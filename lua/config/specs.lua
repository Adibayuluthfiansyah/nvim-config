local function copilot_buffer(buf)
  return vim.bo[buf].buflisted and vim.bo[buf].buftype == "" and not require("config.performance").huge(buf)
end

-- Import repository-owned specs without traversing Omarchy's theme symlink.
return {
  { import = "plugins.all-themes" },
  {
    "folke/persistence.nvim",
    opts = function()
      require("config.sessions").setup()
    end,
    keys = {
      {
        "<leader>qs",
        function()
          require("config.sessions").load()
        end,
        desc = "Restore Session",
      },
      {
        "<leader>qw",
        function()
          require("config.sessions").save()
        end,
        desc = "Save Session",
      },
      {
        "<leader>qS",
        function()
          require("config.sessions").select()
        end,
        desc = "Select Session",
      },
      {
        "<leader>ql",
        function()
          local file = require("persistence").last()
          if file then
            require("config.sessions").load(file)
          else
            vim.notify("No saved sessions")
          end
        end,
        desc = "Restore Last Session",
      },
    },
  },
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
    "nvim-neotest/neotest",
    optional = true,
    opts = {
      diagnostic = { enabled = false },
      status = { virtual_text = false },
      output = { open_on_run = false },
      consumers = { buffer_diagnostics = require("config.test_diagnostics") },
    },
  },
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
  {
    "zbirenbaum/copilot.lua",
    event = function()
      return {}
    end,
    init = function()
      vim.api.nvim_create_autocmd("InsertEnter", {
        group = vim.api.nvim_create_augroup("horizon_copilot", { clear = true }),
        callback = function(ev)
          if package.loaded.copilot then
            return true
          end
          if copilot_buffer(ev.buf) then
            vim.defer_fn(function()
              require("copilot")
            end, 100)
            return true
          end
        end,
      })
    end,
    opts = { should_attach = copilot_buffer },
    cmd = "Copilot",
    build = false,
  },
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      -- Rust and clangd both request codelldb. Mason rejects the second install.
      opts.ensure_installed = vim.iter(opts.ensure_installed or {}):unique():totable()
    end,
  },
}
