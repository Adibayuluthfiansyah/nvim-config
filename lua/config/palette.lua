-- Centralized Refined Dark Monokai Pro design system.
-- Single source of truth for surfaces, typography hierarchy, accents, modes, and icons.
local M = {}

M.colors = {
  -- Surfaces (subtle elevation ladder, zero grey-purple haze)
  bg = "#111216",
  bg_nc = "#16181e",
  panel = "#0d0f13",
  statusline = "#161920",
  statusline_pill = "#20242c",
  input = "#151820",
  float = "#1b1f28",
  cursorline = "#1b1e25",
  selection = "#303947",
  selection_bright = "#414b5e",
  border = "#404651",
  border_focus = "#656f80",
  indent = "#282d36",

  -- Foregrounds (WCAG AA/AAA on #111216 and #101115)
  fg = "#f4f2eb",
  fg_sec = "#c1c6d2",
  fg_muted = "#9ca2ac",
  fg_subtle = "#7d8290",

  accent = "#ebbd90",
  -- Authentic Monokai Pro accents
  pink = "#ff6188",
  red = "#ff6188",
  green = "#a9dc76",
  yellow = "#ffd866",
  cyan = "#78dce8",
  purple = "#ab9df2",
  orange = "#fc9867",

  -- Blended semantic tints (computed cleanly onto #111216)
  diff_add = "#14291f",
  diff_change = "#15232f",
  diff_delete = "#311921",
  diff_text = "#244358",

  diag_error_bg = "#1f0e14",
  diag_warn_bg = "#1f1a0d",
  diag_info_bg = "#0e1d22",
  diag_hint_bg = "#181424",

  -- Subtle mode cursorline tints
  mode_normal_bg = "#1b1e25",
  mode_insert_bg = "#10191c",
  mode_visual_bg = "#171420",
  mode_replace_bg = "#1e1116",
  mode_command_bg = "#1c1910",
}

M.modes = {
  n = { name = "NORMAL", fg = M.colors.green, bg = M.colors.mode_normal_bg },
  i = { name = "INSERT", fg = M.colors.cyan, bg = M.colors.mode_insert_bg },
  v = { name = "VISUAL", fg = M.colors.purple, bg = M.colors.mode_visual_bg },
  V = { name = "V-LINE", fg = M.colors.purple, bg = M.colors.mode_visual_bg },
  ["\22"] = { name = "V-BLOCK", fg = M.colors.purple, bg = M.colors.mode_visual_bg },
  R = { name = "REPLACE", fg = M.colors.pink, bg = M.colors.mode_replace_bg },
  c = { name = "COMMAND", fg = M.colors.yellow, bg = M.colors.mode_command_bg },
  t = { name = "TERM", fg = M.colors.orange, bg = M.colors.mode_normal_bg },
}

M.icons = {
  diagnostics = { Error = " ", Warn = " ", Info = " ", Hint = " " },
  git = { added = " ", modified = " ", removed = " ", branch = "" },
  dap = {
    Breakpoint = " ",
    BreakpointCondition = " ",
    BreakpointRejected = " ",
    LogPoint = " ",
    Stopped = "󰁕 ",
  },
  sep = { left = "", right = "" },
  fold = { open = "", close = "", badge = "󰁂" },
}

function M.is_monokai()
  return vim.g.colors_name == "monokai-pro" or vim.g.colors_name == nil
end

--- Apply centralized Refined Dark highlights across core UI and plugins.
function M.apply_highlights()
  require("config.surfaces").apply(M)
  if vim.g.colors_name == "flexoki" and vim.o.background == "light" then
    vim.api.nvim_set_hl(0, "Comment", { fg = M.colors.fg_muted, italic = true })
    vim.api.nvim_set_hl(0, "LineNr", { fg = M.colors.fg_muted })
    vim.api.nvim_set_hl(0, "DiagnosticWarn", { fg = M.colors.yellow })
  end
  if not M.is_monokai() then
    return
  end
  local c = M.colors
  local set = vim.api.nvim_set_hl

  local groups = {
    -- Core surfaces
    Normal = { fg = c.fg, bg = c.bg },
    Comment = { fg = c.fg_muted, italic = true },
    LspInlayHint = { fg = "#909aaa" },
    NormalNC = { fg = c.fg_sec, bg = c.bg_nc },
    EndOfBuffer = { fg = c.bg },
    SignColumn = { fg = c.fg_subtle, bg = c.bg },
    FoldColumn = { fg = c.fg_subtle, bg = c.bg },
    LineNr = { fg = c.fg_subtle, bg = c.bg },
    CursorLine = { bg = c.cursorline },
    CursorLineNr = { fg = c.yellow, bg = c.cursorline, bold = true },
    Visual = { bg = c.selection },
    VisualNOS = { bg = c.selection },
    ColorColumn = { bg = c.panel },
    WinSeparator = { fg = c.border, bg = c.bg },
    VertSplit = { fg = c.border, bg = c.bg },

    -- Floating surfaces & menus
    NormalFloat = { fg = c.fg, bg = c.float, blend = 0 },
    FloatBorder = { fg = c.border_focus, bg = c.float, blend = 0 },
    FloatTitle = { fg = c.yellow, bg = c.float, bold = true },
    FloatFooter = { fg = c.fg_muted, bg = c.float },
    Pmenu = { fg = c.fg_sec, bg = c.float, blend = 0 },
    PmenuSel = { fg = c.fg, bg = c.selection, bold = true },
    PmenuSbar = { bg = c.float },
    PmenuThumb = { bg = c.border_focus },

    -- Statusline, Winbar, Tabline (zero grey strips)
    StatusLine = { fg = c.fg_sec, bg = c.statusline },
    StatusLineNC = { fg = c.fg_muted, bg = c.bg_nc },
    WinBar = { fg = c.fg_sec, bg = c.panel },
    WinBarNC = { fg = c.fg_muted, bg = c.bg_nc },
    TabLine = { fg = c.fg_muted, bg = c.panel },
    TabLineFill = { fg = c.fg_muted, bg = c.panel },
    TabLineSel = { fg = c.fg, bg = c.statusline_pill, bold = true },

    -- Search & Folding
    Search = { fg = "#f2daaa", bg = "#463923" },
    IncSearch = { fg = c.bg, bg = c.orange, bold = true },
    CurSearch = { fg = c.bg, bg = c.orange, bold = true },
    Folded = { fg = c.fg_muted, bg = c.panel },
    MatchParen = { fg = c.fg, bg = c.selection_bright, bold = true, underline = true, sp = c.accent },

    -- Diagnostics
    DiagnosticError = { fg = c.pink },
    DiagnosticWarn = { fg = c.yellow },
    DiagnosticInfo = { fg = c.cyan },
    DiagnosticHint = { fg = c.purple },
    DiagnosticVirtualTextError = { fg = c.pink, bg = c.diag_error_bg },
    DiagnosticVirtualTextWarn = { fg = c.yellow, bg = c.diag_warn_bg },
    DiagnosticVirtualTextInfo = { fg = c.cyan, bg = c.diag_info_bg },
    DiagnosticVirtualTextHint = { fg = c.purple, bg = c.diag_hint_bg },

    -- Snacks Explorer & Picker (deep near-black)
    SnacksNormal = { fg = c.fg, bg = c.panel },
    SnacksNormalNC = { fg = c.fg_sec, bg = c.bg_nc },
    SnacksWinBar = { fg = c.yellow, bg = c.panel, bold = true },
    SnacksWinBarNC = { fg = c.fg_muted, bg = c.bg_nc },
    SnacksTitle = { fg = c.yellow, bg = c.panel, bold = true },
    SnacksPicker = { fg = c.fg, bg = c.panel },
    SnacksPickerNormal = { fg = c.fg, bg = c.panel },
    SnacksPickerList = { fg = c.fg_sec, bg = c.panel },
    SnacksPickerListTitle = { fg = c.yellow, bg = c.panel, bold = true },
    SnacksPickerListBorder = { fg = c.border, bg = c.panel },
    SnacksPickerListCursorLine = { fg = c.fg, bg = c.selection, bold = true },
    SnacksPickerInput = { fg = c.fg, bg = c.input },
    SnacksPickerInputTitle = { fg = c.cyan, bg = c.input, bold = true },
    SnacksPickerInputBorder = { fg = c.border_focus, bg = c.input },
    SnacksPickerPreview = { fg = c.fg, bg = c.float },
    SnacksPickerPreviewTitle = { fg = c.green, bg = c.float, bold = true },
    SnacksPickerPreviewBorder = { fg = c.border, bg = c.float },
    SnacksPickerTitle = { fg = c.yellow, bg = c.panel, bold = true },
    SnacksPickerBorder = { fg = c.border, bg = c.panel },
    SnacksPickerPrompt = { fg = c.cyan, bg = c.input, bold = true },
    SnacksPickerTotals = { fg = c.fg_muted, bg = c.input },
    SnacksPickerFile = { fg = c.fg_sec },
    SnacksPickerDirectory = { fg = c.cyan, bold = true },
    SnacksPickerDir = { fg = c.fg_muted },
    SnacksPickerTree = { fg = c.border },
    SnacksPickerPathHidden = { fg = c.fg_muted },
    SnacksPickerPathIgnored = { fg = c.fg_subtle },
    SnacksPickerMatch = { fg = c.accent, bold = true },
    SnacksPickerSelected = { fg = c.accent, bold = true },
    SnacksPickerGitStatusAdded = { fg = c.green },
    SnacksPickerGitStatusModified = { fg = c.yellow },
    SnacksPickerGitStatusDeleted = { fg = c.pink },
    SnacksPickerGitStatusUntracked = { fg = c.cyan },
    SnacksPickerGitStatusIgnored = { fg = c.fg_subtle },

    -- Snacks Indent & Scope Chunks
    SnacksIndent = { fg = c.indent },
    SnacksIndentScope = { fg = "#718499" },
    SnacksIndentChunk = { fg = "#718499" },

    -- Blink completion UI
    BlinkCmpMenu = { fg = c.fg_sec, bg = c.float },
    BlinkCmpMenuBorder = { fg = c.border_focus, bg = c.float },
    BlinkCmpMenuSelection = { fg = c.fg, bg = c.selection, bold = true },
    BlinkCmpDoc = { fg = c.fg_sec, bg = c.float },
    BlinkCmpDocBorder = { fg = c.border_focus, bg = c.float },
    BlinkCmpDocSeparator = { fg = c.border, bg = c.float },
    BlinkCmpSignatureHelp = { fg = c.fg_sec, bg = c.float },
    BlinkCmpSignatureHelpBorder = { fg = c.border_focus, bg = c.float },
    BlinkCmpLabel = { fg = c.fg },
    BlinkCmpLabelMatch = { fg = c.accent, bold = true },
    BlinkCmpLabelDeprecated = { fg = c.fg_muted, strikethrough = true },
    BlinkCmpSource = { fg = c.fg_muted },
    BlinkCmpGhostText = { fg = c.fg_subtle, italic = true },
    BlinkCmpKindFunction = { fg = c.green },
    BlinkCmpKindMethod = { fg = c.green },
    BlinkCmpKindConstructor = { fg = c.green },
    BlinkCmpKindClass = { fg = c.cyan },
    BlinkCmpKindInterface = { fg = c.cyan },
    BlinkCmpKindStruct = { fg = c.cyan },
    BlinkCmpKindModule = { fg = c.cyan },
    BlinkCmpKindVariable = { fg = c.fg },
    BlinkCmpKindField = { fg = c.fg_sec },
    BlinkCmpKindProperty = { fg = c.fg_sec },
    BlinkCmpKindKeyword = { fg = c.pink },
    BlinkCmpKindOperator = { fg = c.pink },
    BlinkCmpKindSnippet = { fg = c.orange },
    BlinkCmpKindText = { fg = c.fg_sec },
    BlinkCmpKindConstant = { fg = c.purple },
    BlinkCmpKindEnum = { fg = c.purple },
    BlinkCmpKindEnumMember = { fg = c.purple },
    BlinkCmpKindValue = { fg = c.purple },
    BlinkCmpKindFile = { fg = c.yellow },
    BlinkCmpKindFolder = { fg = c.yellow },
    BlinkCmpKindCopilot = { fg = c.cyan },

    -- Dropbar (Interactive Breadcrumbs)
    DropBarIconUISeparator = { fg = c.fg_subtle, bg = c.panel },
    DropBarIconUISeparatorMenu = { fg = c.fg_subtle, bg = c.float },
    DropBarMenuNormalFloat = { fg = c.fg, bg = c.float },
    DropBarMenuHoverEntry = { fg = c.fg, bg = c.selection, bold = true },
    DropBarMenuCurrentContext = { fg = c.yellow, bg = c.selection },
    DropBarCurrentContext = { fg = c.fg, bg = c.panel, bold = true },
    DropBarKindFile = { fg = c.fg, bg = c.panel },
    DropBarKindFolder = { fg = c.fg_muted, bg = c.panel, bold = false },
    DropBarKindFunction = { fg = c.green, bg = c.panel },
    DropBarKindMethod = { fg = c.green, bg = c.panel },
    DropBarKindClass = { fg = c.cyan, bg = c.panel },
    DropBarKindStruct = { fg = c.cyan, bg = c.panel },
    DropBarKindInterface = { fg = c.cyan, bg = c.panel },
    DropBarKindModule = { fg = c.purple, bg = c.panel },

    -- Treesitter Context (sticky header)
    TreesitterContext = { bg = c.input },
    TreesitterContextLineNumber = { fg = c.fg_muted, bg = c.input },
    TreesitterContextBottom = { sp = c.border, underline = true },

    -- Rainbow Delimiters (restrained 4-color Monokai cycle)
    RainbowDelimiterYellow = { fg = c.yellow },
    RainbowDelimiterCyan = { fg = c.cyan },
    RainbowDelimiterViolet = { fg = c.purple },
    RainbowDelimiterOrange = { fg = c.orange },

    -- Satellite scrollbar
    SatelliteBar = { bg = c.selection },
    SatelliteCursor = { fg = c.fg_muted },
    SatelliteSearch = { fg = c.yellow },
    SatelliteDiagnosticError = { fg = c.pink },
    SatelliteDiagnosticWarn = { fg = c.yellow },
    SatelliteDiagnosticInfo = { fg = c.cyan },
    SatelliteDiagnosticHint = { fg = c.purple },
    SatelliteGitSignsAdd = { fg = c.green },
    SatelliteGitSignsChange = { fg = c.cyan },
    SatelliteGitSignsDelete = { fg = c.pink },

    -- Unified Floating UI (WhichKey, Noice, Trouble, Lazy, Mason)
    WhichKeyNormal = { fg = c.fg, bg = c.float },
    WhichKeyBorder = { fg = c.border_focus, bg = c.float },
    WhichKeyTitle = { fg = c.yellow, bg = c.float, bold = true },
    WhichKeyGroup = { fg = c.cyan },
    WhichKeyDesc = { fg = c.fg_sec },
    WhichKeySeparator = { fg = c.fg_subtle },
    NoiceCmdlinePopup = { fg = c.fg, bg = c.float },
    NoiceCmdlinePopupBorder = { fg = c.border_focus, bg = c.float },
    NoiceCmdlinePopupTitle = { fg = c.yellow, bg = c.float, bold = true },
    NoiceCmdlineIcon = { fg = c.cyan, bg = c.float },
    NoiceCmdlineIconSearch = { fg = c.yellow, bg = c.float },
    NoiceConfirm = { fg = c.fg, bg = c.float },
    NoiceConfirmBorder = { fg = c.border_focus, bg = c.float },
    NoiceMini = { fg = c.fg_sec, bg = c.float },
    NoiceLspProgressTitle = { fg = c.fg_sec, bg = c.float },
    NoiceLspProgressClient = { fg = c.cyan, bg = c.float, bold = true },
    NoiceLspProgressSpinner = { fg = c.green, bg = c.float },
    NoiceFormatProgressDone = { fg = c.bg, bg = c.green, bold = true },
    NoiceFormatProgressTodo = { fg = c.fg_sec, bg = c.selection },
    TroubleNormal = { fg = c.fg_sec, bg = c.panel },
    TroubleNormalNC = { fg = c.fg_muted, bg = c.bg_nc },

    -- Git, Diffview, DAP, Neotest
    DiffAdd = { bg = c.diff_add },
    DiffChange = { bg = c.diff_change },
    DiffDelete = { fg = c.fg_muted, bg = c.diff_delete },
    DiffText = { bg = c.diff_text, bold = true },
    GitSignsAdd = { fg = c.green, bg = c.bg },
    GitSignsChange = { fg = c.cyan, bg = c.bg },
    GitSignsDelete = { fg = c.pink, bg = c.bg },
    GitSignsCurrentLineBlame = { fg = c.fg_subtle, italic = true },
    DiffviewNormal = { fg = c.fg_sec, bg = c.panel },
    DiffviewFilePanelTitle = { fg = c.cyan, bg = c.panel, bold = true },
    DiffviewFilePanelCounter = { fg = c.cyan, bg = c.panel },
    DapStoppedLine = { bg = "#392b1a" },
    DapBreakpoint = { fg = c.pink },
    DapBreakpointCondition = { fg = c.yellow },
    DapLogPoint = { fg = c.cyan },
    DapUIFloatBorder = { fg = c.border_focus, bg = c.float },
    NeotestBorder = { fg = c.border_focus, bg = c.float },
    NeotestPassed = { fg = c.green },
    NeotestFailed = { fg = c.pink },
    NeotestRunning = { fg = c.yellow },
    NeotestSkipped = { fg = c.fg_muted },

    -- Render Markdown (Monokai documentation surfaces)
    RenderMarkdownH1Bg = { fg = c.accent, bg = "#30251e", bold = true },
    RenderMarkdownH2Bg = { fg = c.fg, bg = "#222831", bold = true },
    RenderMarkdownH3Bg = { fg = c.fg_sec, bg = c.input, bold = true },
    RenderMarkdownH4Bg = { fg = c.fg_sec, bg = c.panel, bold = true },
    RenderMarkdownH5Bg = { fg = c.fg_sec, bg = c.panel, bold = true },
    RenderMarkdownH6Bg = { fg = c.fg_sec, bg = c.panel, bold = true },
    RenderMarkdownCode = { bg = c.input },
    RenderMarkdownCodeInline = { fg = c.cyan, bg = c.statusline_pill },
    RenderMarkdownDash = { fg = c.border_focus },
    RenderMarkdownTableHead = { fg = c.yellow, bold = true },
    RenderMarkdownTableRow = { fg = c.fg_sec },
    RenderMarkdownQuote = { fg = c.purple, italic = true },
    RenderMarkdownChecked = { fg = c.green },
    RenderMarkdownUnchecked = { fg = c.fg_muted },

    -- Mini Animate & Treewalker & Visual Whitespace
    MiniAnimateNormalFloat = { bg = c.selection },
    TreewalkerHighlight = { bg = c.selection_bright },
    VisualNonText = { fg = c.fg_subtle, bg = c.selection },
  }

  for _, level in ipairs({ "Error", "Warn", "Info", "Debug", "Trace" }) do
    groups["SnacksNotifier" .. level] = { fg = c.fg, bg = c.float }
    groups["SnacksNotifierBorder" .. level] = { fg = c.border_focus, bg = c.float }
  end

  for name, val in pairs(groups) do
    set(0, name, val)
  end
end

return M
