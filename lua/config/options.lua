require("config.remote_clipboard").setup()
-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
vim.opt.relativenumber = true
vim.g.lazyvim_explorer = "snacks"
vim.g.omni_sql_no_default_maps = 1

vim.o.winborder = "rounded"
vim.opt.pumblend = 0
vim.opt.winblend = 0
vim.opt.mousemoveevent = true
if vim.env.NVIM_REDUCED_MOTION == "1" then
  vim.g.snacks_animate = false
  vim.g.minianimate_disable = true
end
