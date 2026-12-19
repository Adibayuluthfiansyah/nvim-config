local palette = require("config.palette")

return {
  -- Strictly one color-preview provider: disable mini.hipatterns and native LSP color fill.
  { "nvim-mini/mini.hipatterns", enabled = false },

  {
    "brenoprata10/nvim-highlight-colors",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      render = "virtual",
      virtual_symbol = "■",
      virtual_symbol_prefix = "",
      virtual_symbol_suffix = " ",
      virtual_symbol_position = "inline",
      enable_hex = true,
      enable_short_hex = true,
      enable_rgb = true,
      enable_hsl = true,
      enable_var_usage = true,
      enable_named_colors = true,
      enable_tailwind = true,
      exclude_filetypes = { "bigfile", "snacks_dashboard", "lazy", "mason", "markdown" },
      exclude_buftypes = { "nofile", "terminal", "prompt" },
    },
    config = function(_, opts)
      if vim.lsp and vim.lsp.document_color and vim.lsp.document_color.enable then
        pcall(vim.lsp.document_color.enable, false)
      end
      local colors = require("nvim-highlight-colors")
      colors.setup(opts)
      if vim.g.rice_colors == false then
        colors.turnOff()
      end
    end,
  },

  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown", "norg", "rmd", "org", "codecompanion" },
    opts = {
      heading = {
        enabled = true,
        sign = false,
        icons = { "▎ ", "▎▎ ", "▎▎▎ ", "▪ ", "▫ ", "· " },
        width = "block",
        left_pad = 1,
        right_pad = 2,
      },
      code = {
        enabled = true,
        sign = false,
        style = "full",
        width = "block",
        left_pad = 2,
        right_pad = 2,
        border = "thin",
      },
      bullet = {
        icons = { "●", "○", "◆", "◇" },
      },
      checkbox = {
        enabled = true,
        unchecked = { icon = "󰄱 " },
        checked = { icon = "󰱒 " },
      },
      pipe_table = {
        preset = "round",
      },
      quote = {
        icon = "▎",
      },
      dash = {
        icon = "─",
      },
    },
  },

  {
    "mfussenegger/nvim-dap",
    optional = true,
    opts = function()
      local icons = palette.icons.dap
      vim.fn.sign_define("DapBreakpoint", { text = icons.Breakpoint, texthl = "DapBreakpoint" })
      vim.fn.sign_define(
        "DapBreakpointCondition",
        { text = icons.BreakpointCondition, texthl = "DapBreakpointCondition" }
      )
      vim.fn.sign_define("DapBreakpointRejected", { text = icons.BreakpointRejected, texthl = "DiagnosticError" })
      vim.fn.sign_define("DapLogPoint", { text = icons.LogPoint, texthl = "DapLogPoint" })
      vim.fn.sign_define("DapStopped", { text = icons.Stopped, texthl = "DiagnosticWarn", linehl = "DapStoppedLine" })
    end,
  },

  {
    "rcarriga/nvim-dap-ui",
    optional = true,
    opts = {
      floating = { border = "rounded" },
      icons = { expanded = "", collapsed = "", current_frame = "󰁕" },
    },
  },
}
