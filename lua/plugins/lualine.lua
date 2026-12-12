local palette = require("config.palette")
local c = palette.colors

local function build_theme()
  local pill = { bg = c.statusline_pill, fg = c.fg_sec }
  local base = { bg = c.statusline, fg = c.fg_muted }
  local inactive = { bg = c.bg_nc, fg = c.fg_muted }
  return {
    normal = {
      a = { bg = c.green, fg = c.bg, gui = "bold" },
      b = pill,
      c = base,
    },
    insert = {
      a = { bg = c.cyan, fg = c.bg, gui = "bold" },
      b = pill,
      c = base,
    },
    visual = {
      a = { bg = c.purple, fg = c.bg, gui = "bold" },
      b = pill,
      c = base,
    },
    replace = {
      a = { bg = c.pink, fg = c.bg, gui = "bold" },
      b = pill,
      c = base,
    },
    command = {
      a = { bg = c.yellow, fg = c.bg, gui = "bold" },
      b = pill,
      c = base,
    },
    terminal = {
      a = { bg = c.orange, fg = c.bg, gui = "bold" },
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
    opts.options.theme = palette.is_monokai() and build_theme() or "auto"
    opts.options.globalstatus = true
    opts.options.section_separators = { left = "", right = "" }
    opts.options.component_separators = { left = "", right = "" }
    opts.options.disabled_filetypes = {
      statusline = {},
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
        separator = { left = "", right = "" },
        padding = { left = 1, right = 1 },
      },
    }

    sections.lualine_b = {
      {
        "branch",
        icon = palette.icons.git.branch,
        color = { fg = c.purple, bg = c.statusline_pill, gui = "bold" },
        on_click = function()
          pcall(vim.cmd, "DiffviewOpen")
        end,
      },
      {
        "diff",
        symbols = {
          added = palette.icons.git.added,
          modified = palette.icons.git.modified,
          removed = palette.icons.git.removed,
        },
        diff_color = {
          added = { fg = c.green },
          modified = { fg = c.yellow },
          removed = { fg = c.pink },
        },
        cond = is_wide(90),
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
        color = { fg = c.fg_muted, bg = c.statusline },
      },
      {
        LazyVim.lualine.pretty_path({ modified_sign = " ●", length = 3 }),
        cond = function()
          return vim.bo.buftype == "" and vim.bo.filetype ~= "snacks_dashboard"
        end,
        color = { fg = c.fg_sec, bg = c.statusline },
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
          error = { fg = c.pink },
          warn = { fg = c.yellow },
          info = { fg = c.cyan },
          hint = { fg = c.purple },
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
        color = { fg = c.pink, bg = c.statusline, gui = "bold" },
      },
      {
        function()
          return " " .. require("dap").status()
        end,
        cond = function()
          return package.loaded["dap"] and require("dap").status() ~= ""
        end,
        color = { fg = c.orange, bg = c.statusline, gui = "bold" },
      },
      {
        function()
          local clients = vim.lsp.get_clients({ bufnr = 0, name = "copilot" })
          return #clients > 0 and "" or ""
        end,
        cond = is_wide(105),
        color = { fg = c.cyan, bg = c.statusline },
        on_click = function()
          pcall(vim.cmd, "Copilot status")
        end,
      },
      {
        function()
          local ok, ws = pcall(require, "config.workspaces")
          if not ok then
            return ""
          end
          local cur = ws.current()
          return cur ~= "default" and ("󰙅 " .. cur) or ""
        end,
        cond = is_wide(100),
        color = { fg = c.yellow, bg = c.statusline },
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
          return rice.profile() == "lightweight" and "󰌪 LITE" or "󰣇 V3"
        end,
        cond = is_wide(115),
        color = { fg = c.fg_muted, bg = c.statusline },
        on_click = function()
          require("config.rice").toggle_profile()
        end,
      },
    }

    sections.lualine_y = {
      {
        "lsp_status",
        icon = " ",
        show_name = true,
        symbols = { separator = ", ", done = "" },
        cond = is_wide(110),
        color = { fg = c.cyan, bg = c.statusline_pill },
        on_click = function()
          pcall(vim.cmd, "checkhealth vim.lsp")
        end,
      },
      {
        "progress",
        color = { fg = c.fg_sec, bg = c.statusline_pill },
      },
    }

    sections.lualine_z = {
      {
        "location",
        separator = { left = "", right = "" },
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
            color = { fg = c.yellow, bg = c.statusline_pill, gui = "bold" },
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
            separator = { left = "", right = "" },
          },
        },
      },
    }
  end,
}
