return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        bashls = { mason = false, enabled = vim.fn.executable("bash-language-server") == 1 },
      },
    },
  },
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = function(_, opts)
      opts.linters_by_ft = opts.linters_by_ft or {}
      if vim.fn.executable("bash-language-server") == 0 then
        if vim.fn.executable("shellcheck") == 1 then
          opts.linters_by_ft.sh = { "shellcheck" }
        elseif vim.fn.executable("bash") == 1 then
          opts.linters_by_ft.sh = { "bash" }
        end
      end
    end,
  },
}
