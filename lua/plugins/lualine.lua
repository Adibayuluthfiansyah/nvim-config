local palette = require("config.palette")
local c = palette.colors

local workspaces = require("config.workspaces")
local labels = {
  studio = { " Studio", "fg_sec" },
  focus = { "◉ Focus", "fg_muted" },
  debug = { " Debug", "accent" },
  git = { " Git", "cyan" },
  docs = { " Docs", "fg_sec" },
}

local function build_theme()
  require("config.surfaces").apply(palette)
  local pill = { bg = c.statusline, fg = c.fg_sec }
  local base = { bg = c.statusline, fg = c.fg_muted }
  local inactive = { bg = c.bg_nc, fg = c.fg_muted }
  return {
    normal = {
      a = { bg = c.statusline, fg = c.accent, gui = "bold" },
      b = pill,
      c = base,
    },
    insert = {
      a = { bg = c.statusline, fg = c.cyan, gui = "bold" },
      b = pill,
      c = base,
    },
    visual = {
      a = { bg = c.statusline, fg = c.purple, gui = "bold" },
      b = pill,
      c = base,
    },
    replace = {
      a = { bg = c.statusline, fg = c.pink, gui = "bold" },
      b = pill,
      c = base,
    },
    command = {
      a = { bg = c.statusline, fg = c.yellow, gui = "bold" },
      b = pill,
      c = base,
    },
    terminal = {
      a = { bg = c.statusline, fg = c.orange, gui = "bold" },
      b = pill,
      c = base,
    },
    inactive = {
      a = inactive,
      b = inactive,
      c = inactive,
    },
  }
end

local function is_wide(min_cols)
  return function()
    return vim.o.columns >= (min_cols or 100)
  end
end

return {
  "nvim-lualine/lualine.nvim",
  opts = function(_, opts)
    opts.options = opts.options or {}
    opts.options.theme = build_theme
    opts.options.globalstatus = true
    opts.options.section_separators = { left = "", right = "" }
    opts.options.component_separators = { left = "", right = "" }
    opts.options.disabled_filetypes = {
      statusline = { "snacks_dashboard" },
      winbar = {},
    }

    local mode_map = {
      NORMAL = "NOR",
      INSERT = "INS",
      VISUAL = "VIS",
      ["V-LINE"] = "V-L",
      ["V-BLOCK"] = "V-B",
      REPLACE = "REP",
      COMMAND = "CMD",
      TERMINAL = "TRM",
    }

    local sections = opts.sections
    sections.lualine_a = {
      {
        "mode",
        fmt = function(mode)
          if vim.o.columns < 95 then
            return mode_map[mode] or mode:sub(1, 3)
          end
          return mode:sub(1, 1) .. mode:sub(2):lower()
        end,
        separator = "",
        padding = { left = 1, right = 1 },
      },
    }

    sections.lualine_b = {
      {
        "branch",
        icon = palette.icons.git.branch,
        fmt = function(str)
          if not str or str == "" then
            return ""
          end
          local max_w = vim.o.columns >= 120 and 24 or (vim.o.columns >= 95 and 16 or 11)
          if vim.fn.strdisplaywidth(str) <= max_w then
            return str
          end
          return vim.fn.strcharpart(str, 0, max_w - 1) .. "…"
        end,
        cond = function()
          return vim.o.columns >= 72 and workspaces.current() ~= "focus"
        end,
        color = function()
          return { fg = c.fg_sec, bg = c.statusline }
        end,
        on_click = function()
          pcall(vim.cmd, "DiffviewOpen")
        end,
      },
      {
        "diff",
        symbols = {
          added = "+",
          modified = "~",
          removed = "-",
        },
        diff_color = {
          added = "GitSignsAdd",
          modified = "GitSignsChange",
          removed = "GitSignsDelete",
        },
        cond = function()
          return vim.o.columns >= 105 and workspaces.current() ~= "focus"
        end,
        on_click = function()
          if Snacks and Snacks.picker then
            Snacks.picker.git_diff()
          end
        end,
      },
    }

    sections.lualine_c = {
      {
        function()
          if vim.bo.filetype == "snacks_dashboard" then
            return "Dashboard"
          end
          if vim.bo.filetype == "snacks_terminal" then
            return "Terminal"
          end
          if vim.b.snacks_explorer then
            return "Explorer"
          end
          if vim.bo.filetype:match("^snacks_picker") then
            return "Picker"
          end
          return ""
        end,
        cond = function()
          return vim.bo.filetype == "snacks_dashboard"
            or vim.bo.filetype == "snacks_terminal"
            or vim.b.snacks_explorer == true
            or vim.bo.filetype:match("^snacks_picker") ~= nil
        end,
        color = function()
          return { fg = c.fg_muted, bg = c.statusline }
        end,
      },
      {
        "filename",
        path = 0,
        symbols = { modified = " ●", readonly = " 󰌾", unnamed = "[No Name]" },
        cond = function()
          return vim.bo.buftype == ""
            and vim.bo.filetype ~= "snacks_dashboard"
            and (vim.o.columns < 100 or workspaces.current() == "focus")
        end,
        color = function()
          return { fg = c.fg, bg = c.statusline }
        end,
      },
      {
        LazyVim.lualine.pretty_path({ modified_sign = " ●", length = 3 }),
        cond = function()
          return vim.bo.buftype == ""
            and vim.bo.filetype ~= "snacks_dashboard"
            and vim.o.columns >= 100
            and workspaces.current() ~= "focus"
        end,
        color = function()
          return { fg = c.fg_sec, bg = c.statusline }
        end,
      },
      {
        "diagnostics",
        symbols = {
          error = palette.icons.diagnostics.Error,
          warn = palette.icons.diagnostics.Warn,
          info = palette.icons.diagnostics.Info,
          hint = palette.icons.diagnostics.Hint,
        },
        diagnostics_color = {
          error = "DiagnosticError",
          warn = "DiagnosticWarn",
          info = "DiagnosticInfo",
          hint = "DiagnosticHint",
        },
        on_click = function()
          pcall(vim.cmd, "Trouble diagnostics toggle")
        end,
      },
    }

    sections.lualine_x = {
      {
        function()
          local reg = vim.fn.reg_recording()
          return reg ~= "" and ("󰑋 @" .. reg) or ""
        end,
        cond = function()
          return vim.fn.reg_recording() ~= ""
        end,
        color = function()
          return { fg = c.pink, bg = c.statusline, gui = "bold" }
        end,
      },
      {
        function()
          return " " .. require("dap").status()
        end,
        cond = function()
          return package.loaded["dap"] and require("dap").status() ~= ""
        end,
        color = function()
          return { fg = c.orange, bg = c.statusline, gui = "bold" }
        end,
      },
      {
        function()
          local clients = vim.lsp.get_clients({ bufnr = 0, name = "copilot" })
          return #clients > 0 and "" or ""
        end,
        cond = function()
          return vim.o.columns >= 115 and workspaces.current() ~= "focus"
        end,
        color = function()
          return { fg = c.cyan, bg = c.statusline }
        end,
        on_click = function()
          pcall(vim.cmd, "Copilot status")
        end,
      },
      {
        function()
          local label = labels[workspaces.current()]
          return label and label[1] or ""
        end,
        cond = function()
          local ws = workspaces.current()
          if ws == "debug" or ws == "git" then
            return vim.o.columns >= 75
          end
          return vim.o.columns >= 95 and ws ~= "focus"
        end,
        color = function()
          local label = labels[workspaces.current()]
          return { fg = label and c[label[2]] or c.fg_sec, bg = c.statusline }
        end,
        on_click = function()
          require("config.workspaces").pick()
        end,
      },
      {
        function()
          local ok, rice = pcall(require, "config.rice")
          if not ok then
            return ""
          end
          return rice.profile() == "lightweight" and "Lite" or "V5"
        end,
        cond = function()
          return vim.o.columns >= 130 and workspaces.current() == "default"
        end,
        color = function()
          return { fg = c.fg_muted, bg = c.statusline }
        end,
        on_click = function()
          require("config.rice").toggle_profile()
        end,
      },
    }

    sections.lualine_y = {
      {
        "lsp_status",
        icon = "",
        show_name = true,
        symbols = { separator = ", ", done = "", spinner = { "…" } },
        fmt = function(str)
          if vim.fn.strdisplaywidth(str) > 20 then
            return vim.fn.strcharpart(str, 0, 19) .. "…"
          end
          return str
        end,
        cond = function()
          local ws = workspaces.current()
          return vim.o.columns >= 100 and ws ~= "focus" and ws ~= "docs"
        end,
        color = function()
          return { fg = c.cyan, bg = c.statusline }
        end,
        on_click = function()
          pcall(vim.cmd, "checkhealth vim.lsp")
        end,
      },
      {
        "progress",
        cond = function()
          return vim.o.columns >= 105 and workspaces.current() ~= "focus"
        end,
        color = function()
          return { fg = c.fg_sec, bg = c.statusline }
        end,
      },
    }

    sections.lualine_z = {
      {
        "location",
        separator = "",
        padding = { left = 1, right = 1 },
      },
    }

    -- Clean special-buffer extensions with near-black base (no grey strip)
    opts.extensions = opts.extensions or {}
    opts.extensions[#opts.extensions + 1] = {
      filetypes = {
        "snacks_picker_input",
        "snacks_picker_list",
        "snacks_picker_preview",
        "snacks_terminal",
        "snacks_dashboard",
        "trouble",
        "DiffviewFiles",
      },
      sections = {
        lualine_a = sections.lualine_a,
        lualine_b = {
          {
            function()
              local ft = vim.bo.filetype
              if ft == "snacks_dashboard" then
                return "Dashboard"
              elseif ft == "snacks_terminal" then
                return "Terminal"
              elseif ft == "trouble" then
                return "Trouble"
              elseif ft == "DiffviewFiles" then
                return "Git Diff"
              end
              return vim.b.snacks_explorer and "Explorer" or "Picker"
            end,
            color = function()
              return { fg = c.yellow, bg = c.statusline, gui = "bold" }
            end,
          },
        },
        lualine_c = {},
        lualine_x = sections.lualine_x,
        lualine_y = {},
        lualine_z = {
          {
            function()
              return vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
            end,
            icon = "󰉋",
            separator = "",
          },
        },
      },
    }
  end,
}
