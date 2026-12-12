-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

local rice_group = vim.api.nvim_create_augroup("rice_ultra_black", { clear = true })

vim.api.nvim_create_autocmd("ColorScheme", {
  group = rice_group,
  callback = function()
    require("config.palette").apply_highlights()
  end,
})

-- Native zero-plugin dynamic mode highlights (does not interfere with Smear Cursor).
vim.api.nvim_create_autocmd("ModeChanged", {
  group = rice_group,
  callback = function()
    local palette = require("config.palette")
    if not palette.is_monokai() then
      return
    end
    local ok, rice = pcall(require, "config.rice")
    if ok and not rice.mode_highlights_enabled() then
      return
    end
    local m = vim.fn.mode(1):sub(1, 1)
    local style = palette.modes[m] or palette.modes.n
    vim.api.nvim_set_hl(0, "CursorLineNr", { fg = style.fg, bg = style.bg, bold = true })
    vim.api.nvim_set_hl(0, "CursorLine", { bg = style.bg })
  end,
})

-- Guard large files (>512KB) against expensive optional decorations.
vim.api.nvim_create_autocmd("BufReadPre", {
  group = rice_group,
  callback = function(ev)
    local name = vim.api.nvim_buf_get_name(ev.buf)
    if name == "" then
      return
    end
    local stat = vim.uv.fs_stat(name)
    if stat and stat.size > 512 * 1024 then
      vim.b[ev.buf].snacks_indent = false
      vim.b[ev.buf].snacks_scroll = false
    end
  end,
})
