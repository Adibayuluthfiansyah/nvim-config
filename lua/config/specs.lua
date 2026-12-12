-- Import repository-owned specs without traversing Omarchy's theme symlink.
return {
  { import = "plugins.all-themes" },
  { import = "plugins.animations" },
  { import = "plugins.colorscheme" },
  { import = "plugins.dashboard" },
  { import = "plugins.disable-news-alert" },
  { import = "plugins.editor-ux" },
  { import = "plugins.git" },
  { import = "plugins.go" },
  { import = "plugins.lualine" },
  { import = "plugins.markdownlint" },
  { import = "plugins.rich-content" },
  { import = "plugins.shell" },
  { import = "plugins.tmux-navigator" },
  { import = "plugins.typos-lsp" },
  { import = "plugins.ui" },
  -- Keep account sign-in an explicit action for fresh installs.
  { "zbirenbaum/copilot.lua", build = false },
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      -- Rust and clangd both request codelldb. Mason rejects the second install.
      opts.ensure_installed = vim.iter(opts.ensure_installed or {}):unique():totable()
    end,
  },
}
