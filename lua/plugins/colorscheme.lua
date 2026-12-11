return {
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = function()
        require("monokai-pro").load()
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
      plugins = { bufferline = { underline_selected = true } },
      -- The pinned theme reapplies its Snacks groups on module load.
      disabled_plugins = { "folke/snacks.nvim" },
      override_palette = function(filter)
        if filter == "pro" then
          return {
            background = "#141316",
            dark1 = "#1b1a1f",
            dark2 = "#161519",
            text = "#f2f1f3",
            dimmed1 = "#c9c7cc",
            dimmed2 = "#aaa6b3",
            dimmed3 = "#92909c",
            dimmed4 = "#706a78",
            dimmed5 = "#34313b",
          }
        end
        return {}
      end,
      override_scheme = function(_, palette)
        if palette.background == "#141316" then
          return {
            editor = {
              lineHighlightBackground = "#1d1b21",
              selectionBackground = "#2a2730",
              findMatchBackground = "#473a23",
              findMatchHighlightBackground = "#352c20",
            },
            editorSuggestWidget = {
              background = "#201f24",
              foreground = palette.dimmed1,
              selectedBackground = "#35313e",
            },
            editorHoverWidget = { background = "#201f24" },
            statusBar = { background = "#1b1a1f" },
            tab = {
              activeBackground = "#2a2730",
              activeForeground = palette.text,
              activeBorder = palette.accent4,
              inactiveBackground = palette.dark1,
              unfocusedActiveBackground = "#24212a",
            },
          }
        end
      end,
      override = function(scheme)
        local base = scheme.base
        local bg = scheme.editor.background
        local colors = require("monokai-pro.colors")
        local panel = scheme.sideBar.background
        local float = scheme.editorSuggestWidget.background
        local selection = scheme.editorSuggestWidget.selectedBackground
        local inactive = colors.blend(bg, 0.86, "#000000")
        local border = colors.blend(bg, 0.42, base.dimmed2)
        local highlights = {
          NormalNC = { bg = inactive, fg = scheme.editor.foreground },
          NormalFloat = { bg = float, fg = scheme.editor.foreground, blend = 0 },
          FloatBorder = { fg = border, bg = float, blend = 0 },
          FloatTitle = { fg = base.yellow, bg = float, bold = true },
          WinSeparator = { fg = colors.blend(bg, 0.48, base.dimmed2) },
          CursorLine = { bg = scheme.editor.lineHighlightBackground },
          CursorLineNr = { fg = base.yellow, bold = true },
          Visual = { bg = scheme.editor.selectionBackground },
          Pmenu = { link = "NormalFloat" },
          PmenuSel = { fg = scheme.editor.foreground, bg = selection, bold = true },
          Folded = { fg = base.dimmed1, bg = panel },
          WinBar = { fg = base.dimmed1, bg = bg },
          WinBarNC = { fg = base.dimmed2, bg = inactive },
          BlinkCmpMenuBorder = { link = "FloatBorder" },
          BlinkCmpDocBorder = { link = "FloatBorder" },
          BlinkCmpSignatureHelpBorder = { link = "FloatBorder" },
          BlinkCmpLabelMatch = { fg = base.cyan, bold = true },
          SnacksDashboardNormal = { fg = scheme.editor.foreground, bg = bg },
          SnacksDashboardHeader = { fg = base.green },
          SnacksDashboardDesc = { fg = scheme.editor.foreground },
          SnacksDashboardIcon = { fg = base.cyan },
          SnacksDashboardKey = { fg = base.yellow, bold = true },
          SnacksDashboardFooter = { fg = base.dimmed2 },
          SnacksDashboardSpecial = { fg = base.yellow, bold = true },
          SnacksTitle = { fg = base.yellow, bg = panel, bold = true },
          SnacksPickerTitle = { fg = base.yellow, bg = panel, bold = true },
          SnacksPickerPrompt = { fg = base.cyan, bold = true },
          SnacksPickerTotals = { fg = base.dimmed2 },
          SnacksPicker = { fg = scheme.editor.foreground, bg = panel },
          SnacksPickerList = { fg = scheme.editor.foreground, bg = panel },
          SnacksPickerInput = { fg = scheme.editor.foreground, bg = float },
          SnacksPickerPreview = { link = "NormalFloat" },
          SnacksPickerBorder = { fg = border, bg = panel },
          SnacksPickerInputBorder = { link = "FloatBorder" },
          SnacksPickerPreviewBorder = { link = "FloatBorder" },
          SnacksPickerFile = { fg = scheme.editor.foreground },
          SnacksPickerDirectory = { fg = base.cyan, bold = true },
          SnacksPickerDir = { fg = base.dimmed2 },
          SnacksPickerTree = { fg = border },
          SnacksPickerPathHidden = { fg = base.dimmed1 },
          SnacksPickerPathIgnored = { fg = base.dimmed2 },
          SnacksPickerListCursorLine = { fg = scheme.editor.foreground, bg = selection, bold = true },
          SnacksPickerMatch = { fg = base.yellow, bold = true },
          SnacksPickerGitStatusAdded = { fg = base.green },
          SnacksPickerGitStatusModified = { fg = base.yellow },
          SnacksPickerGitStatusDeleted = { fg = base.red },
          SnacksPickerGitStatusUntracked = { fg = base.cyan },
          SnacksIndent = { fg = base.dimmed5 },
          SnacksIndentScope = { fg = base.dimmed2 },
          WhichKeyNormal = { link = "NormalFloat" },
          WhichKeyBorder = { link = "FloatBorder" },
          NoiceCmdlinePopup = { link = "NormalFloat" },
          NoiceCmdlinePopupBorder = { link = "FloatBorder" },
          MiniAnimateNormalFloat = { bg = base.dimmed3 },
          DapUIFloatBorder = { link = "FloatBorder" },
          NeotestBorder = { link = "FloatBorder" },
        }
        for _, level in ipairs({ "Error", "Warn", "Info", "Debug", "Trace" }) do
          highlights["SnacksNotifier" .. level] = { link = "NormalFloat" }
        end
        return highlights
      end,
    },
  },
}
