local palette = require("config.palette")

local performance = require("config.performance")
local color_ns = vim.api.nvim_create_namespace("nvim-highlight-colors")

local function skip_swatches(buf)
  local skip = performance.skip_colors(buf)
  if skip and not vim.b[buf].rice_swatches_skipped then
    vim.api.nvim_buf_clear_namespace(buf, color_ns, 0, -1)
    vim.b[buf].rice_swatches_skipped = true
  elseif not skip and vim.b[buf].rice_swatches_skipped then
    vim.b[buf].rice_swatches_skipped = nil
  end
  return skip
end

return {
  -- Strictly one color-preview provider: disable mini.hipatterns and native LSP color fill.
  { "nvim-mini/mini.hipatterns", enabled = false },

  {
    "brenoprata10/nvim-highlight-colors",
    event = "VeryLazy",
    opts = {
      render = "virtual",
      virtual_symbol = "■",
      virtual_symbol_prefix = " ",
      virtual_symbol_suffix = "",
      virtual_symbol_position = "eol",
      enable_hex = true,
      enable_short_hex = true,
      enable_rgb = true,
      enable_hsl = true,
      enable_var_usage = false,
      enable_named_colors = true,
      enable_tailwind = true,
      exclude_buffer = skip_swatches,
      exclude_filetypes = { "bigfile", "snacks_dashboard", "lazy", "mason", "markdown" },
      exclude_buftypes = { "nofile", "terminal", "prompt" },
    },
    config = function(_, opts)
      if vim.lsp and vim.lsp.document_color and vim.lsp.document_color.enable then
        pcall(vim.lsp.document_color.enable, false)
      end
      local colors = require("nvim-highlight-colors")
      local utils = require("nvim-highlight-colors.utils")
      local render = utils.highlight_lsp_document_color
      utils.highlight_lsp_document_color = function(response, buf, ...)
        if colors.is_active() and vim.api.nvim_buf_is_loaded(buf) and not performance.skip_colors(buf) then
          return render(response, buf, ...)
        end
      end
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
    opts = function(_, opts)
      opts.layouts = {
        {
          elements = { "scopes", "breakpoints", "stacks", "watches" },
          position = "left",
          size = math.min(40, math.floor(vim.o.columns / 3)),
        },
        { elements = { "repl", "console" }, position = "bottom", size = math.min(10, math.floor(vim.o.lines / 3)) },
      }
      opts.floating = { border = "rounded", max_width = 0.85, max_height = 0.75 }
      opts.icons = { expanded = "", collapsed = "", current_frame = "󰁕" }
    end,
  },
}
