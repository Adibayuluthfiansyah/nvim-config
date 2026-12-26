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

local function fit(text, width, tail)
  if vim.fn.strdisplaywidth(text) <= width then
    return text
  end
  local suffix = tail and vim.fn.strcharpart(text, math.max(0, vim.fn.strchars(text) - 8)) or ""
  local prefix = vim.fn.strcharpart(text, 0, width - 1 - vim.fn.strdisplaywidth(suffix))
  while #prefix > 0 and vim.fn.strdisplaywidth(prefix .. "…" .. suffix) > width do
    prefix = vim.fn.strcharpart(prefix, 0, vim.fn.strchars(prefix) - 1)
  end
  return prefix .. "…" .. suffix
end

local function activity()
  local tasks = package.loaded["config.tasks"]
  local task = tasks and tasks.running()
  if task then
    return "▶ " .. task
  end
  local test = package.loaded.neotest
  if not (test and test.state) then
    return ""
  end
  for _, id in ipairs(test.state.adapter_ids()) do
    local counts = test.state.status_counts(id, { buffer = vim.api.nvim_get_current_buf() })
    if counts and counts.running > 0 then
      return "▶ tests"
    end
    if counts and counts.failed > 0 then
      return "✗ " .. counts.failed
    end
  end
  return ""
end

local function filename()
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" then
    path = "[No Name]"
  end
  local width = vim.o.columns
  local name = vim.fs.basename(path)
  if width >= 115 and workspaces.current() ~= "focus" then
    local dir = vim.fs.basename(vim.fs.dirname(path))
    if dir ~= "" and dir ~= "." then
      name = dir .. "/" .. name
    end
  end
  local limit = width < 85 and 20 or width < 115 and 27 or math.min(60, math.floor(width * 0.32))
  local text = fit(name, limit, true) .. (vim.bo.modified and " ●" or "") .. (vim.bo.readonly and " 󰌾" or "")
  return (text:gsub("%%", "%%%%"))
end

return {
  "nvim-lualine/lualine.nvim",
  opts = function(_, opts)
    vim.api.nvim_create_autocmd("User", {
      group = vim.api.nvim_create_augroup("horizon_dap_status", { clear = true }),
      pattern = "DapProgressUpdate",
      callback = function()
        require("lualine").refresh({ place = { "statusline" } })
      end,
    })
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
        function()
          return vim.b.gitsigns_head or ""
        end,
        icon = palette.icons.git.branch,
        fmt = function(str)
          if not str or str == "" then
            return ""
          end
          local max_w = vim.o.columns >= 120 and 24 or (vim.o.columns >= 95 and 16 or 11)
          str = fit(str, max_w)
          return (str:gsub("%%", "%%%%"))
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
        source = function()
          local status = vim.b.gitsigns_status_dict
          if status then
            return { added = status.added, modified = status.changed, removed = status.removed }
          end
        end,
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
        filename,
        cond = function()
          return vim.bo.buftype == "" and vim.bo.filetype ~= "snacks_dashboard"
        end,
        color = function()
          return { fg = c.fg, bg = c.statusline }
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
        activity,
        color = function()
          return { fg = c.accent, bg = c.statusline, bold = true }
        end,
      },
      {
        require("config.performance").label,
        color = "DiagnosticWarn",
      },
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
          local dap = package.loaded.dap
          local status = dap and dap.session() and dap.status() or ""
          return status ~= "" and " " .. fit(status, vim.o.columns < 100 and 8 or 18) or ""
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
          return package.loaded.copilot ~= nil and vim.o.columns >= 115 and workspaces.current() ~= "focus"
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
          return require("config.rice").profile() == "lightweight" and "Lite" or "V5.4"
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
          return fit(str, vim.o.columns < 130 and 12 or 20)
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
              return (fit(vim.fs.basename(vim.fn.getcwd()), 18):gsub("%%", "%%%%"))
            end,
            icon = "󰉋",
            separator = "",
          },
        },
      },
    }
  end,
}
