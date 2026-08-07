return {
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      opts.options.theme = "auto"
      table.insert(opts.sections.lualine_x, {
        function()
          local enc = vim.bo.fileencoding ~= "" and vim.bo.fileencoding or vim.bo.encoding
          return enc:upper()
        end,
      })
    end,
  },
}
