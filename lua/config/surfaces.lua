local M = {}
local defaults

function M.mix(a, b, t)
  local function channel(i)
    return math.floor(tonumber(a:sub(i, i + 1), 16) * (1 - t) + tonumber(b:sub(i, i + 1), 16) * t + 0.5)
  end
  return ("#%02x%02x%02x"):format(channel(2), channel(4), channel(6))
end

local function read(group, key, fallback)
  local n = vim.api.nvim_get_hl(0, { name = group, link = false, create = false })[key]
  return n and ("#%06x"):format(n) or fallback
end

-- Resolve foreign themes from the active highlights. Never change syntax groups.
function M.apply(palette)
  local c = palette.colors
  defaults = defaults or vim.deepcopy(c)
  local pro = palette.is_monokai()
  local light = not pro and vim.o.background == "light"
  if pro then
    for k, v in pairs(defaults) do
      c[k] = v
    end
  else
    c.bg = read("Normal", "bg", light and "#fffcf0" or "#101417")
    c.fg = read("Normal", "fg", light and "#22201d" or "#e2e9eb")
    local function tint(t)
      return M.mix(c.bg, c.fg, t)
    end
    c.fg_sec, c.fg_muted, c.fg_subtle = tint(0.84), tint(0.68), tint(0.55)
    c.panel, c.bg_nc, c.statusline, c.input = tint(0.04), tint(0.025), tint(0.06), tint(0.05)
    c.float, c.selection, c.border, c.border_focus = tint(0.075), tint(0.17), tint(0.22), tint(0.36)
    if light and vim.g.colors_name == "flexoki" then
      c.border_focus = tint(0.52)
    end
    c.statusline_pill = c.statusline
    for k, v in pairs({
      pink = "DiagnosticError",
      yellow = "DiagnosticWarn",
      cyan = "DiagnosticInfo",
      green = "String",
      purple = "Constant",
      orange = "Number",
      accent = "Title",
    }) do
      c[k] = M.mix(read(v, "fg", c.fg), c.fg, light and 0.42 or 0.18)
    end
    for _, group in ipairs({
      "NormalFloat",
      "Pmenu",
      "BlinkCmpMenu",
      "BlinkCmpDoc",
      "BlinkCmpSignatureHelp",
      "NoiceCmdlinePopup",
      "NoiceMini",
      "WhichKeyNormal",
      "SnacksNormal",
      "SnacksPicker",
      "SnacksPickerNormal",
      "SnacksPickerBox",
      "SnacksPickerInput",
      "SnacksPickerPreview",
      "SnacksPickerList",
      "SnacksNormalNC",
      "LazyNormal",
      "MasonNormal",
    }) do
      vim.api.nvim_set_hl(0, group, { bg = c.float, fg = c.fg, blend = 0 })
    end
    for _, group in ipairs({
      "FloatBorder",
      "BlinkCmpMenuBorder",
      "BlinkCmpDocBorder",
      "BlinkCmpSignatureHelpBorder",
      "WhichKeyBorder",
      "NoiceCmdlinePopupBorder",
      "SnacksPickerInputBorder",
      "SnacksPickerPreviewBorder",
      "SnacksPickerListBorder",
      "SnacksPickerBoxBorder",
    }) do
      vim.api.nvim_set_hl(0, group, { fg = c.border_focus, bg = c.float, blend = 0 })
    end
    for _, group in ipairs({ "BlinkCmpMenuSelection", "PmenuSel", "SnacksPickerListCursorLine" }) do
      vim.api.nvim_set_hl(0, group, { fg = c.fg, bg = c.selection, bold = true })
    end
  end
  local function set(group, fg, bg, bold)
    vim.api.nvim_set_hl(0, group, { fg = fg, bg = bg, bold = bold })
  end
  if not pro then
    if not read("NormalNC", "bg") then
      set("NormalNC", c.fg_sec, c.bg_nc)
    end
    if not read("DapStoppedLine", "bg") then
      set("DapStoppedLine", nil, M.mix(c.bg, c.yellow, 0.20))
    end
  end
  set("SnacksDim", light and c.fg_muted or c.fg_subtle)
  set("SnacksDashboardNormal", c.fg, c.bg)
  set("OrbitKey", c.accent, c.bg, true)
  set("OrbitText", M.mix(c.fg, c.bg, 0.14), c.bg)
  set("OrbitTitle", c.fg, c.bg, true)
  set("OrbitSoft", c.fg_muted, c.bg)
  set("OrbitIcon", pro and "#acb4c2" or c.fg_sec, c.bg)
  set("OrbitRule", M.mix(c.bg, c.fg_muted, 0.52), c.bg)
  set("OrbitChoice", c.fg, c.selection, true)
  set("OrbitSelectedKey", c.bg, c.accent, true)
  set("YankyPut", nil, M.mix(c.bg, c.cyan, 0.19))
  set("HorizonYank", nil, M.mix(c.bg, c.green, 0.19))
  set("HorizonUndo", nil, M.mix(c.bg, c.accent, 0.22))
  set("HorizonRedo", nil, M.mix(c.bg, c.cyan, 0.22))
  local icons = {
    Branch = { "#646d7c", "#8b897f" },
    Folder = { "#e2bc83", "#774b12" },
    Closed = { "#c4ad89", "#6d5738" },
    Source = { "#82b4d9", "#26587e" },
    Cpp = { "#a69de0", "#57478c" },
    TypeScript = { "#70b7e8", "#155889" },
    JavaScript = { "#dfc477", "#715508" },
    Python = { "#88b8ca", "#315968" },
    Go = { "#70c4c7", "#106060" },
    Rust = { "#d59178", "#883e27" },
    Header = { "#aba1c7", "#675881" },
    Test = { "#9bb587", "#496434" },
    Doc = { "#8eb6b1", "#3f646a" },
    Config = { "#c39f85", "#80573f" },
  }
  for k, pair in pairs(icons) do
    set("Horizon" .. k, pair[light and 2 or 1])
  end
  set("HorizonFile", pro and "#a6adba" or c.fg_sec)
  set("HorizonActive", c.fg, nil, true)
  set("HorizonRoot", c.fg, nil, true)
  set("HorizonParent", c.accent, nil, true)
  set("HorizonDir", c.fg_sec, nil, true)
  set("HorizonClosedDir", c.fg_sec)
  set("HorizonPin", c.accent, nil, true)
end
return M
