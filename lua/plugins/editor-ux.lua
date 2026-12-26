-- Advanced editor UX: interactive breadcrumbs, compact inline diagnostics,
-- restrained rainbow delimiters, sticky context, and intelligent scrollbar.
local excluded_fts = {
  "snacks_dashboard",
  "snacks_picker_input",
  "snacks_picker_list",
  "snacks_picker_preview",
  "snacks_terminal",
  "snacks_layout_box",
  "trouble",
  "help",
  "lazy",
  "mason",
  "DiffviewFiles",
  "DiffviewFileHistory",
  "dap-repl",
  "dapui_watches",
  "dapui_stacks",
  "dapui_breakpoints",
  "dapui_scopes",
  "dapui_console",
  "neotest-summary",
  "neotest-output-panel",
  "bigfile",
}

return {
  -- Strictly one breadcrumb provider: dropbar replaces nvim-navic.
  { "SmiteshP/nvim-navic", enabled = false },

  {
    "Bekaboo/dropbar.nvim",
    event = "VeryLazy",
    opts = {
      icons = {
        ui = {
          bar = { separator = "  ", extends = "…" },
          menu = { separator = " ", indicator = "" },
        },
      },
      sources = {
        path = {
          max_depth = 3,
          relative_to = function(buf, win)
            if vim.api.nvim_win_get_width(win) < 85 then
              return vim.fs.dirname(vim.api.nvim_buf_get_name(buf))
            end
            return vim.fn.getcwd(vim.fn.win_id2win(win))
          end,
        },
      },
      bar = {
        enable = function(buf, win, _)
          if vim.g.rice_breadcrumbs == false then
            return false
          end
          if not vim.api.nvim_buf_is_valid(buf) or not vim.api.nvim_win_is_valid(win) then
            return false
          end
          if vim.fn.win_gettype(win) ~= "" or vim.wo[win].winbar ~= "" then
            return false
          end
          local bt = vim.bo[buf].buftype
          local ft = vim.bo[buf].filetype
          if bt ~= "" or ft == "" or vim.tbl_contains(excluded_fts, ft) then
            return false
          end
          local name = vim.api.nvim_buf_get_name(buf)
          if name == "" then
            return false
          end
          return not require("config.performance").huge(buf)
        end,
      },
      menu = {
        win_configs = { border = "rounded" },
      },
    },
    keys = {
      {
        "<leader>cB",
        function()
          require("dropbar.api").pick()
        end,
        desc = "Pick Breadcrumb Symbol",
      },
      {
        "[;",
        function()
          require("dropbar.api").goto_context_start()
        end,
        desc = "Go to Context Start",
      },
      {
        "];",
        function()
          require("dropbar.api").select_next_context()
        end,
        desc = "Next Context",
      },
    },
  },

  {
    "rachartier/tiny-inline-diagnostic.nvim",
    event = "LspAttach",
    priority = 1000,
    opts = {
      preset = "modern",
      transparent_bg = false,
      options = {
        show_source = { enabled = true, if_many = true },
        use_icons_from_diagnostic = true,
        throttle = 20,
        softwrap = 28,
        add_messages = {
          display_count = true,
        },
        multilines = { enabled = true, always_show = false },
        show_all_diags_on_cursorline = true,
        break_line = { enabled = true, after = 36 },
        overflow = { mode = "wrap", padding = 4 },
      },
    },
    config = function(_, opts)
      vim.diagnostic.config({ virtual_text = false })
      require("tiny-inline-diagnostic").setup(opts)
    end,
  },

  {
    "HiPhish/rainbow-delimiters.nvim",
    event = "VeryLazy",
    config = function()
      local rd = require("rainbow-delimiters")
      require("rainbow-delimiters.setup").setup({
        strategy = {
          [""] = rd.strategy["global"],
          vim = rd.strategy["local"],
        },
        query = {
          [""] = "rainbow-delimiters",
          lua = "rainbow-blocks",
        },
        -- Restrained 4-color Monokai nesting cycle
        highlight = {
          "RainbowDelimiterYellow",
          "RainbowDelimiterCyan",
          "RainbowDelimiterViolet",
          "RainbowDelimiterOrange",
        },
        blacklist = { "bigfile", "markdown", "snacks_dashboard" },
      })
      if vim.g.rice_rainbow == false then
        pcall(rd.disable, 0)
      end
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter-context",
    opts = {
      max_lines = 2,
      multiline_threshold = 1,
      trim_scope = "outer",
      mode = "cursor",
    },
    config = function(_, opts)
      opts.enable = vim.g.rice_context ~= false
      require("treesitter-context").setup(opts)
    end,
  },

  {
    "lewis6991/satellite.nvim",
    event = "VeryLazy",
    opts = {
      current_only = false,
      winblend = 0,
      zindex = 40,
      excluded_filetypes = excluded_fts,
      handlers = {
        cursor = { enable = true },
        search = { enable = false },
        diagnostic = { enable = true, signs = { "-", "=", "≡" } },
        gitsigns = { enable = true, signs = { add = "│", change = "│", delete = "-" } },
        marks = { enable = true, show_builtins = false },
        quickfix = { enable = false },
      },
    },
    config = function(_, opts)
      require("satellite").setup(opts)
      require("config.performance").setup()
    end,
  },

  -- Keep the buffer-local source action off the global preview key.
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        lua_ls = { exit_timeout = 2000 },
        ["*"] = {
          keys = {
            { "<leader>cA", false },
            { "<leader>cO", LazyVim.lsp.action.source, desc = "Source Action", has = "codeAction" },
          },
        },
      },
    },
  },

  -- Live diff preview for LSP code actions via Snacks picker.
  {
    "rachartier/tiny-code-action.nvim",
    event = "LspAttach",
    dependencies = { "folke/snacks.nvim" },
    opts = {
      backend = "vim",
      picker = "snacks",
    },
    keys = {
      {
        "<leader>cA",
        function()
          require("tiny-code-action").code_action()
        end,
        mode = { "n", "x" },
        desc = "Code Action (Diff Preview)",
      },
    },
  },

  -- Syntax-tree navigation and structural node swapping (Alt+Arrows avoids tmux & LazyVim Alt+jk).
  {
    "aaronik/treewalker.nvim",
    cmd = "Treewalker",
    opts = function()
      local reduced = vim.env.NVIM_REDUCED_MOTION == "1" or vim.env.NVIM_RICE_PROFILE == "lightweight"
      return {
        highlight = not reduced,
        highlight_duration = 160,
        highlight_group = "TreewalkerHighlight",
      }
    end,
    keys = {
      { "<M-Up>", "<cmd>Treewalker Up<cr>", mode = { "n", "v" }, desc = "AST Move Up" },
      { "<M-Down>", "<cmd>Treewalker Down<cr>", mode = { "n", "v" }, desc = "AST Move Down" },
      { "<M-Left>", "<cmd>Treewalker Left<cr>", mode = { "n", "v" }, desc = "AST Move Out" },
      { "<M-Right>", "<cmd>Treewalker Right<cr>", mode = { "n", "v" }, desc = "AST Move In" },
      { "<M-S-Up>", "<cmd>Treewalker SwapUp<cr>", mode = "n", desc = "AST Swap Up" },
      { "<M-S-Down>", "<cmd>Treewalker SwapDown<cr>", mode = "n", desc = "AST Swap Down" },
      { "<M-S-Left>", "<cmd>Treewalker SwapLeft<cr>", mode = "n", desc = "AST Swap Left" },
      { "<M-S-Right>", "<cmd>Treewalker SwapRight<cr>", mode = "n", desc = "AST Swap Right" },
    },
  },

  -- Selection-only whitespace feedback (zero clutter in Normal mode).
  {
    "mcauley-penney/visual-whitespace.nvim",
    event = "ModeChanged *:[vV\22]",
    opts = {
      highlight = { link = "VisualNonText" },
      list_chars = {
        space = "·",
        tab = "↦",
        nbsp = "␣",
      },
      fileformat_chars = {
        unix = "↵",
      },
    },
  },
}
