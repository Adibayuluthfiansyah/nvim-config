local M = {}

function M.get_colors()
  local function hl(name, attr, default)
    local ok, result = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
    if ok and result[attr] then
      return string.format("#%06x", result[attr])
    end
    return default
  end

  local normal_fg = hl("Normal", "fg", "#ffffff")
  local normal_bg = hl("Normal", "bg", "#1e1e1e")
  local function_fg = hl("Function", "fg", "#007acc")
  local string_fg = hl("String", "fg", "#16825d")
  local keyword_fg = hl("Keyword", "fg", "#68217a")
  local error_fg = hl("Error", "fg", "#c72e0f")
  local comment_fg = hl("Comment", "fg", "#888888")
  local type_fg = hl("Type", "fg", "#ECBE7B")
  local constant_fg = hl("Constant", "fg", "#008080")
  local special_fg = hl("Special", "fg", "#98be65")
  local identifier_fg = hl("Identifier", "fg", "#FF8800")
  local preproc_fg = hl("PreProc", "fg", "#a9a1e1")
  local number_fg = hl("Number", "fg", "#c678dd")
  local boolean_fg = hl("Boolean", "fg", "#51afef")

  return {
    normal = function_fg,
    insert = string_fg,
    visual = keyword_fg,
    replace = error_fg,
    command = keyword_fg,
    fg = normal_fg,
    bg = normal_bg,
    muted = normal_fg,
    dim = comment_fg,
    yellow = type_fg,
    cyan = constant_fg,
    green = special_fg,
    orange = identifier_fg,
    violet = preproc_fg,
    magenta = number_fg,
    blue = boolean_fg,
    red = error_fg,
  }
end

local mode_names = {
  n = "NORMAL",
  no = "NORMAL",
  i = "INSERT",
  ic = "INSERT",
  ix = "INSERT",
  v = "VISUAL",
  V = "VISUAL LINE",
  ["\22"] = "VISUAL BLOCK",
  s = "SELECT",
  S = "SELECT LINE",
  ["\19"] = "SELECT BLOCK",
  R = "REPLACE",
  Rv = "REPLACE",
  c = "CMD",
  cv = "EX",
  ce = "EX",
  t = "TERMINAL",
}

local function hide_in_width()
  return vim.fn.winwidth(0) > 80
end

local function build_opts()
  local c = M.get_colors()

  local mode_color = {
    n = c.normal,
    i = c.insert,
    v = c.visual,
    ["\22"] = c.visual,
    V = c.visual,
    c = c.command,
    no = c.normal,
    s = c.visual,
    S = c.visual,
    ["\19"] = c.visual,
    ic = c.insert,
    ix = c.insert,
    R = c.replace,
    Rv = c.replace,
    cv = c.command,
    ce = c.command,
    r = c.command,
    rm = c.command,
    ["r?"] = c.command,
    ["!"] = c.normal,
    t = c.terminal,
  }

  local config = {
    options = {
      component_separators = "",
      section_separators = { left = "", right = "" },
      theme = "tokyonight",
      globalstatus = true,
    },
    sections = {
      lualine_a = {},
      lualine_b = {},
      lualine_y = {},
      lualine_z = {},
      lualine_c = {},
      lualine_x = {},
    },
    inactive_sections = {
      lualine_a = {},
      lualine_b = {},
      lualine_y = {},
      lualine_z = {},
      lualine_c = {},
      lualine_x = {},
    },
  }

  local function ins_left(component)
    table.insert(config.sections.lualine_c, component)
  end

  local function ins_right(component)
    table.insert(config.sections.lualine_x, component)
  end

  ins_left {
    function()
      return "▊"
    end,
    color = { fg = c.blue },
    padding = { left = 0, right = 1 },
  }

  ins_left {
    function()
      local m = vim.api.nvim_get_mode().mode
      local reg = vim.fn.reg_recording()
      if reg ~= "" then
        return "REC @" .. reg
      end
      return mode_names[m] or m:upper()
    end,
    color = function()
      return { fg = mode_color[vim.fn.mode()] or c.fg, gui = "bold" }
    end,
    padding = { right = 1 },
  }

  ins_left {
    "filename",
    path = 1,
    symbols = { modified = "  ●", readonly = "  " },
    color = { fg = c.magenta, gui = "bold" },
  }

  ins_left {
    function()
      local clients = vim.lsp.get_clients({ bufnr = 0 })
      if #clients == 0 then
        return ""
      end
      local names = vim.tbl_map(function(v)
        return v.name
      end, clients)
      return " " .. table.concat(names, " ")
    end,
    color = { fg = c.green, gui = "bold" },
  }

  ins_left {
    "diagnostics",
    sources = { "nvim_lsp" },
    symbols = { error = " ", warn = " ", info = " ", hint = " " },
    diagnostics_color = {
      error = { fg = c.red },
      warn = { fg = c.yellow },
      info = { fg = c.cyan },
      hint = { fg = c.blue },
    },
  }

  ins_left {
    "searchcount",
    maxcount = 999,
    timeout = 500,
    color = { fg = c.yellow },
  }

  ins_right {
    function()
      local enc = vim.bo.fileencoding ~= "" and vim.bo.fileencoding or vim.bo.encoding
      return " " .. enc:upper()
    end,
    color = { fg = c.green, gui = "bold" },
    cond = hide_in_width,
  }

  ins_right {
    function()
      local ff = vim.bo.fileformat
      local icons = { unix = "LF", dos = "CRLF", mac = "CR" }
      return icons[ff:lower()] or ff:upper()
    end,
    color = { fg = c.green, gui = "bold" },
  }

  ins_right {
    "filetype",
    icon_only = true,
    colored = true,
  }

  ins_right {
    "branch",
    icon = " ",
    color = { fg = c.violet, gui = "bold" },
  }

  ins_right {
    "diff",
    symbols = { added = " ", modified = "󰝤 ", removed = " " },
    diff_color = {
      added = { fg = c.green },
      modified = { fg = c.orange },
      removed = { fg = c.red },
    },
    cond = hide_in_width,
  }

  ins_right {
    function()
      return "▊"
    end,
    color = { fg = c.blue },
    padding = { left = 1 },
  }

  return config
end

_G.__lualine_build_opts = build_opts

return {
  "nvim-lualine/lualine.nvim",
  event = "VeryLazy",
  opts = build_opts,
}
