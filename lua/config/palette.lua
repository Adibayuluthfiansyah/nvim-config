-- Centralized Ultra Black Monokai Pro design system.
-- Single source of truth for surfaces, typography hierarchy, accents, modes, and icons.
local M = {}

M.colors = {
  -- Surfaces (subtle elevation ladder, zero grey-purple haze)
  bg = "#09090b",
  bg_nc = "#060608",
  panel = "#0d0d0f",
  statusline = "#09090b",
  statusline_pill = "#16161a",
  input = "#101012",
  float = "#141416",
  cursorline = "#151518",
  selection = "#242428",
  selection_bright = "#2e2e34",
  border = "#27272b",
  border_focus = "#3f3f46",
  indent = "#1c1c21",

  -- Foregrounds (WCAG AA/AAA on #09090b and #0d0d0f)
  fg = "#fcfcfa",
  fg_sec = "#c9c9cf",
  fg_muted = "#77777f",
  fg_subtle = "#4a4a52",

  -- Authentic Monokai Pro accents
  pink = "#ff6188",
  red = "#ff6188",
  green = "#a9dc76",
  yellow = "#ffd866",
  cyan = "#78dce8",
  purple = "#ab9df2",
  orange = "#fc9867",

  -- Blended semantic tints (computed cleanly onto #09090b)
  diff_add = "#112217",
  diff_change = "#121e26",
  diff_delete = "#261118",
  diff_text = "#1c303d",

  diag_error_bg = "#1f0e14",
  diag_warn_bg = "#1f1a0d",
  diag_info_bg = "#0e1d22",
  diag_hint_bg = "#181424",

  -- Subtle mode cursorline tints
  mode_normal_bg = "#151518",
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
  return vim.env.NVIM_THEME ~= "omarchy" and (vim.g.colors_name == nil or vim.g.colors_name == "monokai-pro")
end

--- Apply centralized Ultra Black highlights across core UI and plugins.
function M.apply_highlights()
  if not M.is_monokai() then
    return
  end
  local c = M.colors
  local set = vim.api.nvim_set_hl

  local groups = {
    -- Core surfaces
    Normal = { fg = c.fg, bg = c.bg },
    NormalNC = { fg = c.fg_sec, bg = c.bg_nc },
    EndOfBuffer = { fg = c.bg, bg = c.bg },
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
    Search = { fg = c.bg, bg = c.yellow, bold = true },
    IncSearch = { fg = c.bg, bg = c.orange, bold = true },
    CurSearch = { fg = c.bg, bg = c.orange, bold = true },
    Folded = { fg = c.fg_muted, bg = c.panel },
    MatchParen = { fg = c.yellow, bg = c.selection, bold = true },

    -- Diagnostics
    DiagnosticError = { fg = c.pink },
    DiagnosticWarn = { fg = c.yellow },
    DiagnosticInfo = { fg = c.cyan },
    DiagnosticHint = { fg = c.purple },
    DiagnosticVirtualTextError = { fg = c.pink, bg = c.diag_error_bg },
    DiagnosticVirtualTextWarn = { fg = c.yellow, bg = c.diag_warn_bg },
    DiagnosticVirtualTextInfo = { fg = c.cyan, bg = c.diag_info_bg },
    DiagnosticVirtualTextHint = { fg = c.purple, bg = c.diag_hint_bg },

    -- Snacks Dashboard (Chiseled Steel 3D heavy-metal Monokai green wordmark)
    SnacksDashboardNormal = { fg = c.fg, bg = c.bg },
    SnacksDashboardHeader = { fg = c.green, bg = c.bg, bold = true },
    SnacksMetalEdge = { fg = "#d8f5ba", bg = c.bg, bold = true },
    SnacksMetalFace = { fg = c.green, bg = c.bg, bold = true },
    SnacksMetalBevel = { fg = "#789950", bg = c.bg, bold = true },
    SnacksMetalSide = { fg = "#4a6336", bg = c.bg },
    SnacksDashboardRule = { fg = c.border, bg = c.bg },
    SnacksDashboardTitle = { fg = "#789950", bg = c.bg, bold = true },
    SnacksDashboardDesc = { fg = c.fg_sec, bg = c.bg },
    SnacksDashboardIcon = { fg = "#789950", bg = c.bg },
    SnacksDashboardKey = { fg = c.green, bg = c.bg, bold = true },
    SnacksDashboardFile = { fg = c.fg_sec, bg = c.bg },
    SnacksDashboardDir = { fg = c.fg_muted, bg = c.bg },
    SnacksDashboardFooter = { fg = c.fg_muted, bg = c.bg },
    SnacksDashboardSpecial = { fg = c.green, bg = c.bg, bold = true },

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
    SnacksPickerPathIgnored = { fg = "#62626c" },
    SnacksPickerMatch = { fg = c.yellow, bold = true },
    SnacksPickerSelected = { fg = c.pink, bold = true },
    SnacksPickerGitStatusAdded = { fg = c.green },
    SnacksPickerGitStatusModified = { fg = c.yellow },
    SnacksPickerGitStatusDeleted = { fg = c.pink },
    SnacksPickerGitStatusUntracked = { fg = c.cyan },
    SnacksPickerGitStatusIgnored = { fg = c.fg_subtle },

    -- Snacks Indent & Scope Chunks
    SnacksIndent = { fg = c.indent },
    SnacksIndentScope = { fg = c.cyan },
    SnacksIndentChunk = { fg = c.cyan },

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
    BlinkCmpLabelMatch = { fg = c.yellow, bold = true },
    BlinkCmpLabelDeprecated = { fg = c.fg_muted, strikethrough = true },
    BlinkCmpSource = { fg = c.fg_muted, italic = true },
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
    DropBarKindFolder = { fg = c.fg_muted, bg = c.panel },
    DropBarKindFunction = { fg = c.green, bg = c.panel },
    DropBarKindMethod = { fg = c.green, bg = c.panel },
    DropBarKindClass = { fg = c.cyan, bg = c.panel },
    DropBarKindStruct = { fg = c.cyan, bg = c.panel },
    DropBarKindInterface = { fg = c.cyan, bg = c.panel },
    DropBarKindModule = { fg = c.purple, bg = c.panel },

    -- Treesitter Context (sticky header)
    TreesitterContext = { bg = c.panel },
    TreesitterContextLineNumber = { fg = c.fg_muted, bg = c.panel },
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
    DiffDelete = { fg = c.fg_subtle, bg = c.diff_delete },
    DiffText = { bg = c.diff_text, bold = true },
    GitSignsAdd = { fg = c.green, bg = c.bg },
    GitSignsChange = { fg = c.cyan, bg = c.bg },
    GitSignsDelete = { fg = c.pink, bg = c.bg },
    GitSignsCurrentLineBlame = { fg = c.fg_subtle, italic = true },
    DiffviewNormal = { fg = c.fg_sec, bg = c.panel },
    DiffviewFilePanelTitle = { fg = c.yellow, bg = c.panel, bold = true },
    DiffviewFilePanelCounter = { fg = c.cyan, bg = c.panel },
    DapStoppedLine = { bg = c.diag_warn_bg },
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
    RenderMarkdownH1Bg = { fg = c.pink, bg = "#1c0f15", bold = true },
    RenderMarkdownH2Bg = { fg = c.orange, bg = "#1c140f", bold = true },
    RenderMarkdownH3Bg = { fg = c.yellow, bg = "#1c190f", bold = true },
    RenderMarkdownH4Bg = { fg = c.green, bg = "#121c10", bold = true },
    RenderMarkdownH5Bg = { fg = c.cyan, bg = "#0f1a1c", bold = true },
    RenderMarkdownH6Bg = { fg = c.purple, bg = "#16121f", bold = true },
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
