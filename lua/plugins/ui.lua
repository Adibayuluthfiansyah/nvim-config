local palette = require("config.palette")
local c = palette.colors

return {
  {
    "akinsho/bufferline.nvim",
    opts = function(_, opts)
      opts.options = vim.tbl_deep_extend("force", opts.options or {}, {
        separator_style = "thin",
        tab_size = 16,
        max_name_length = 22,
        truncate_names = true,
        show_buffer_icons = false,
        show_buffer_close_icons = true,
        buffer_close_icon = "󰅖",
        show_close_icon = false,
        modified_icon = "●",
        indicator = { style = "icon", icon = "▎" },
        hover = { enabled = true, delay = 150, reveal = { "close" } },
        diagnostics = "nvim_lsp",
        offsets = {
          {
            filetype = "snacks_layout_box",
            text = "  Files",
            text_align = "left",
            highlight = "SnacksTitle",
            separator = true,
          },
        },
      })
      opts.highlights = function()
        require("config.surfaces").apply(palette)
        return {
          fill = { bg = c.panel },
          background = { fg = c.fg_muted, bg = c.panel },
          buffer_visible = { fg = c.fg_sec, bg = c.input },
          buffer_selected = { fg = c.fg, bg = c.statusline_pill, bold = true, italic = false },
          indicator_selected = { fg = c.accent, bg = c.statusline_pill },
          indicator_visible = { fg = c.border_focus, bg = c.input },
          separator = { fg = c.border, bg = c.panel },
          separator_visible = { fg = c.border, bg = c.input },
          separator_selected = { fg = c.border, bg = c.statusline_pill },
          modified = { fg = c.yellow, bg = c.panel },
          modified_visible = { fg = c.yellow, bg = c.input },
          modified_selected = { fg = c.yellow, bg = c.statusline_pill },
          close_button = { fg = c.fg_subtle, bg = c.panel },
          close_button_visible = { fg = c.fg_muted, bg = c.input },
          close_button_selected = { fg = c.pink, bg = c.statusline_pill },
          offset_separator = { fg = c.border, bg = c.panel },
          tab = { fg = c.fg_muted, bg = c.panel },
          tab_selected = { fg = c.bg, bg = c.yellow, bold = true },
          tab_separator = { fg = c.border, bg = c.panel },
          tab_separator_selected = { fg = c.yellow, bg = c.panel },
        }
      end
    end,
  },
  {
    "folke/snacks.nvim",
    keys = {
      { "<leader>gd", false },
      {
        "<leader>gH",
        function()
          Snacks.picker.git_diff()
        end,
        desc = "Git Diff Hunks",
      },
      {
        "<leader>su",
        function()
          Snacks.picker.undo()
        end,
        desc = "Undo History (Diff Preview)",
      },
    },
    opts = {
      bigfile = { enabled = true, size = 512 * 1024 },
      words = { enabled = true },
      image = {
        enabled = true,
        doc = { enabled = true, inline = true, float = true, max_width = 72, max_height = 28 },
      },
      notifier = {
        style = "compact",
        timeout = 2800,
        margin = { top = 1, right = 1, bottom = 0 },
      },
      statuscolumn = {
        enabled = true,
        left = { "mark", "sign" },
        right = { "fold", "git" },
        folds = { open = true, git_hl = false },
        git = { patterns = { "GitSign", "MiniDiffSign" } },
      },
      zen = {
        toggles = { dim = true, git_signs = false, diagnostics = false, inlay_hints = false },
        win = { width = 112, backdrop = { transparent = false, blend = 10 } },
      },
      dim = {
        animate = { duration = { step = 8, total = 90 } },
        scope = { min_size = 5, max_size = 24, siblings = true },
      },
      picker = {
        layout = {
          preset = function()
            if vim.o.columns >= 115 then
              return "default"
            elseif vim.o.columns >= 85 then
              return "vertical"
            end
            return "select"
          end,
        },
        win = {
          preview = {
            wo = { wrap = true, linebreak = true },
          },
        },
        sources = {
          explorer = {
            hidden = true,
            ignored = true,
            git_status = true,
            git_status_open = true,
            diagnostics = true,
            diagnostics_open = true,
            format = require("config.files").format,
            layout = require("config.files").layout,
            config = function(opts)
              opts.auto_close = vim.o.columns < 92
              return require("snacks.picker.source.explorer").setup(opts)
            end,
            icons = {
              git = {
                added = "+",
                modified = "M",
                deleted = "−",
                staged = "✓",
                untracked = "?",
                ignored = "·",
                unmerged = "!",
              },
              diagnostics = { Error = "E", Warn = "!", Info = "i", Hint = "·" },
            },
            formatters = { file = { git_status_hl = false } },
            win = {
              list = {
                wo = {
                  winhighlight = "Normal:SnacksPickerList,NormalNC:SnacksNormalNC,CursorLine:SnacksPickerListCursorLine,WinSeparator:WinSeparator",
                },
              },
              input = {
                wo = {
                  winhighlight = "Normal:SnacksPickerInput,NormalNC:SnacksPickerInput,FloatBorder:SnacksPickerInputBorder",
                },
              },
            },
            on_show = function(picker)
              for _, win in ipairs({ picker.input.win, picker.list.win }) do
                if win:buf_valid() then
                  vim.b[win.buf].snacks_explorer = true
                end
              end
            end,
          },
          files = {
            format = require("config.files").format,
          },
          grep = {},
          buffers = {
            layout = { preset = "select" },
          },
          recent = {
            layout = { preset = "ivy" },
          },
          projects = {
            layout = { preset = "select" },
          },
          diagnostics = {
            layout = { preset = "ivy" },
          },
          lsp_symbols = {
            layout = {
              preset = function()
                return vim.o.columns >= 110 and "right" or "vertical"
              end,
            },
          },
          git_log = {},
          help = {
            layout = { preset = "ivy" },
          },
        },
      },
    },
  },
  {
    "saghen/blink.cmp",
    opts = {
      completion = {
        menu = {
          border = "rounded",
          winblend = 0,
          scrollbar = false,
          winhighlight = "Normal:BlinkCmpMenu,FloatBorder:BlinkCmpMenuBorder,CursorLine:BlinkCmpMenuSelection,Search:None",
          draw = {
            gap = 1,
            padding = { 1, 1 },
            columns = {
              { "kind_icon" },
              { "label", "label_description", gap = 1 },
              { "kind", "source_name", gap = 1 },
            },
            components = {
              kind_icon = {
                text = function(ctx)
                  local icon = ctx.kind_icon
                  local ok, hc = pcall(require, "nvim-highlight-colors")
                  if ok and ctx.item.source_name == "LSP" then
                    local color_item = hc.format(ctx.item.documentation, { kind = ctx.kind })
                    if color_item and color_item.abbr ~= "" then
                      icon = color_item.abbr
                    end
                  end
                  return icon .. ctx.icon_gap
                end,
                highlight = function(ctx)
                  local hl = "BlinkCmpKind" .. ctx.kind
                  local ok, hc = pcall(require, "nvim-highlight-colors")
                  if ok and ctx.item.source_name == "LSP" then
                    local color_item = hc.format(ctx.item.documentation, { kind = ctx.kind })
                    if color_item and color_item.abbr_hl_group then
                      hl = color_item.abbr_hl_group
                    end
                  end
                  return hl
                end,
              },
              source_name = {
                text = function(ctx)
                  return "[" .. ctx.source_name .. "]"
                end,
                highlight = "BlinkCmpSource",
              },
            },
          },
        },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 180,
          window = {
            border = "rounded",
            winblend = 0,
            winhighlight = "Normal:BlinkCmpDoc,FloatBorder:BlinkCmpDocBorder",
          },
        },
      },
      signature = {
        enabled = true,
        window = {
          border = "rounded",
          winblend = 0,
          winhighlight = "Normal:BlinkCmpSignatureHelp,FloatBorder:BlinkCmpSignatureHelpBorder",
        },
      },
    },
  },
  {
    "folke/which-key.nvim",
    opts = {
      preset = "helix",
      win = {
        border = "rounded",
        no_overlap = true,
        wo = { winblend = 0 },
      },
      spec = {
        { "<leader>ur", group = "rice", icon = { icon = "󰣇 ", color = "yellow" } },
        { "<leader>uW", group = "workspace", icon = { icon = " ", color = "grey" } },
      },
    },
  },
  {
    "folke/noice.nvim",
    opts = {
      lsp = { progress = { enabled = vim.o.columns < 70 } },
      presets = {
        bottom_search = false,
        command_palette = true,
        long_message_to_split = true,
        lsp_doc_border = true,
      },
      views = {
        cmdline_popup = {
          border = { style = "rounded", padding = { 0, 1 } },
          win_options = {
            winhighlight = "Normal:NoiceCmdlinePopup,FloatBorder:NoiceCmdlinePopupBorder",
          },
        },
        hover = {
          border = { style = "rounded" },
          win_options = {
            winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder",
          },
        },
      },
    },
  },
}
