return {
  {
    "akinsho/bufferline.nvim",
    opts = {
      options = {
        separator_style = "thin",
        tab_size = 12,
        max_name_length = 20,
        show_buffer_close_icons = false,
        show_close_icon = false,
        modified_icon = "●",
        indicator = { style = "icon", icon = "▎" },
        offsets = {
          { filetype = "snacks_layout_box", text = "", text_align = "left", separator = true },
        },
      },
    },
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
    },
    opts = {
      image = { enabled = true },
      notifier = { style = "compact", timeout = 3000 },
      picker = {
        layout = {
          preset = function()
            return vim.o.columns >= 100 and "default" or "vertical"
          end,
        },
        sources = {
          explorer = {
            hidden = true,
            ignored = true,
            git_status = true,
            git_status_open = true,
            layout = { layout = { width = 30, min_width = 24, max_width = 36 } },
            on_show = function(picker)
              for _, win in ipairs({ picker.input.win, picker.list.win }) do
                if win:buf_valid() then
                  vim.b[win.buf].snacks_explorer = true
                end
              end
            end,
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
          winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder,CursorLine:PmenuSel,Search:None",
          draw = { gap = 1 },
        },
        documentation = { window = { border = "rounded", winblend = 0 } },
      },
      signature = { window = { border = "rounded", winblend = 0 } },
    },
  },
  {
    "folke/which-key.nvim",
    opts = { win = { border = "rounded", no_overlap = true } },
  },
}
