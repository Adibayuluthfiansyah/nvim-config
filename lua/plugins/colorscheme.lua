local palette = require("config.palette")
local c = vim.deepcopy(palette.colors)

return {
  {
    "LazyVim/LazyVim",
    opts = {
      icons = {
        dap = { Breakpoint = { " ", "DiagnosticError" }, BreakpointCondition = { " ", "DiagnosticWarn" } },
      },
      colorscheme = function()
        require("monokai-pro").load()
        palette.apply_highlights()
      end,
    },
  },
  {
    "loctvl842/monokai-pro.nvim",
    main = "monokai-pro",
    opts = {
      filter = "pro",
      transparent_background = false,
      terminal_colors = true,
      inc_search = "underline",
      background_clear = {},
      plugins = { bufferline = { underline_selected = false } },
      -- Prevent monokai-pro from reapplying lighter Snacks groups on module load.
      disabled_plugins = { "folke/snacks.nvim" },
      override_palette = function(filter)
        if filter == "pro" then
          return {
            background = c.bg,
            dark1 = c.panel,
            dark2 = c.bg_nc,
            text = c.fg,
            dimmed1 = c.fg_sec,
            dimmed2 = c.fg_muted,
            dimmed3 = "#606068",
            dimmed4 = c.fg_subtle,
            dimmed5 = c.indent,
          }
        end
        return {}
      end,
      override_scheme = function(_, p)
        if p.background == c.bg then
          return {
            editor = {
              background = c.bg,
              foreground = c.fg,
              lineHighlightBackground = c.cursorline,
              selectionBackground = c.selection,
              findMatchBackground = "#3d3218",
              findMatchHighlightBackground = "#2b2312",
            },
            sideBar = {
              background = c.panel,
              foreground = c.fg_sec,
            },
            editorSuggestWidget = {
              background = c.float,
              foreground = c.fg_sec,
              selectedBackground = c.selection,
            },
            editorHoverWidget = { background = c.float },
            statusBar = { background = c.statusline, foreground = c.fg_sec },
            tab = {
              activeBackground = c.statusline_pill,
              activeForeground = c.fg,
              activeBorder = c.green,
              inactiveBackground = c.panel,
              unfocusedActiveBackground = c.input,
            },
          }
        end
      end,
      override = function()
        -- Centralized highlights are applied via palette.apply_highlights() and ColorScheme autocmd.
        return {}
      end,
    },
  },
}
