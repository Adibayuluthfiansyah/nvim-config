require("config.remote_clipboard").setup()
-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
vim.opt.relativenumber = true
vim.g.lazyvim_explorer = "snacks"
vim.g.root_spec = { require("config.project").root_markers, "lsp", { "lua" }, "cwd" }
vim.g.trouble_lualine = false
vim.g.omni_sql_no_default_maps = 1

vim.o.winborder = "rounded"
vim.opt.pumblend = 0
vim.opt.winblend = 0
vim.opt.mousemoveevent = true
local lightweight = vim.env.NVIM_RICE_PROFILE == "lightweight"
if lightweight then
  vim.g.rice_scrollbar = false
  vim.g.rice_colors = false
  vim.g.rice_context = false
  vim.g.rice_rainbow = false
  vim.g.rice_breadcrumbs = false
end
if lightweight or vim.env.NVIM_REDUCED_MOTION == "1" then
  vim.g.snacks_animate = false
  vim.g.minianimate_disable = true
end
