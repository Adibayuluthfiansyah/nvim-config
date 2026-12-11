return {
  "nvim-lualine/lualine.nvim",
  opts = function(_, opts)
    opts.options.theme = "auto"
    opts.options.section_separators = { left = "", right = "" }
    opts.options.component_separators = { left = "", right = "" }

    local sections = opts.sections
    sections.lualine_a = {
      {
        "mode",
        fmt = function(mode)
          return mode:sub(1, 1) .. mode:sub(2):lower()
        end,
      },
    }
    sections.lualine_c = { LazyVim.lualine.pretty_path({ modified_sign = " ●" }), sections.lualine_c[2] }
    sections.lualine_y = {
      { "lsp_status", icon = "", show_name = true, symbols = { separator = ", " } },
      { "filetype", icons_enabled = false },
    }
    sections.lualine_z = { "location" }
    opts.extensions[#opts.extensions + 1] = {
      filetypes = { "snacks_picker_input", "snacks_picker_list", "snacks_picker_preview", "snacks_terminal" },
      sections = {
        lualine_b = {
          function()
            if vim.bo.filetype == "snacks_terminal" then
              return "Terminal"
            end
            return vim.b.snacks_explorer and "Explorer" or "Picker"
          end,
        },
      },
    }
  end,
}
