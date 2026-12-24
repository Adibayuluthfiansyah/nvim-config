-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

local rice_group = vim.api.nvim_create_augroup("event_horizon", { clear = true })

require("config.palette").apply_highlights()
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

-- Restore matchparen only when snacks.bigfile disabled it (respect user :NoMatchParen).
local bigfile_disabled_matchparen = false
vim.api.nvim_create_autocmd("FileType", {
  group = rice_group,
  pattern = "bigfile",
  callback = function()
    local ok, acs = pcall(vim.api.nvim_get_autocmds, { group = "matchparen" })
    if ok and acs and #acs > 0 then
      bigfile_disabled_matchparen = true
    end
  end,
})
vim.api.nvim_create_autocmd("BufEnter", {
  group = rice_group,
  callback = function(ev)
    if not bigfile_disabled_matchparen or vim.bo[ev.buf].filetype == "bigfile" or vim.bo[ev.buf].buftype ~= "" then
      return
    end
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      local b = vim.api.nvim_win_get_buf(win)
      if vim.bo[b].filetype == "bigfile" then
        return
      end
    end
    local name = vim.api.nvim_buf_get_name(ev.buf)
    local stat = name ~= "" and vim.uv.fs_stat(name) or nil
    if not stat or stat.size <= 512 * 1024 then
      bigfile_disabled_matchparen = false
      if vim.fn.exists(":DoMatchParen") == 2 then
        pcall(vim.cmd, "silent! DoMatchParen")
      end
    end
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

-- Tiny Glimmer owns animated yanks. Keep one static cue when motion is off.
pcall(vim.api.nvim_del_augroup_by_name, "lazyvim_highlight_yank")
vim.api.nvim_create_autocmd("TextYankPost", {
  group = rice_group,
  callback = function()
    if
      not package.loaded["tiny-glimmer"]
      or vim.g.rice_glimmer == false
      or require("config.rice").motion_level() == "reduced"
    then
      vim.hl.on_yank({ higroup = "HorizonYank", timeout = 90 })
    end
  end,
})

-- Keep frequent pickers and controls opaque. Only ease in reference floats.
vim.api.nvim_create_autocmd("FileType", {
  group = rice_group,
  pattern = { "help", "markdown" },
  callback = function(ev)
    if not Snacks or vim.g.snacks_animate == false or require("config.rice").motion_level() ~= "full" then
      return
    end
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(ev.buf) then
        return
      end
      for _, win in ipairs(vim.fn.win_findbuf(ev.buf)) do
        local cfg = vim.api.nvim_win_get_config(win)
        if cfg.relative ~= "" and cfg.border and vim.wo[win].winblend == 0 then
          Snacks.animate(6, 0, function(value, ctx)
            if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == ev.buf then
              vim.wo[win].winblend = ctx.done and 0 or value
            end
          end, {
            int = true,
            id = "horizon." .. win,
            duration = { total = 65 },
            easing = "outQuad",
          })
        end
      end
    end)
  end,
})

-- Execute history before the next queued keystroke, even during fast edits.
local history_ns = vim.api.nvim_create_namespace("horizon_history")
local function history(key, group, desc)
  vim.keymap.set("n", key, function()
    local tick = vim.b.changedtick
    vim.cmd.normal({ args = { vim.v.count1 .. vim.keycode(key) }, bang = true })
    if
      tick == vim.b.changedtick
      or vim.g.rice_glimmer == false
      or require("config.rice").motion_level() == "reduced"
    then
      return
    end
    local pos = { vim.fn.line(".") - 1, 0 }
    vim.hl.range(vim.api.nvim_get_current_buf(), history_ns, group, pos, pos, { regtype = "V", timeout = 220 })
  end, { desc = desc })
end
history("u", "HorizonUndo", "Undo")
history("<C-r>", "HorizonRedo", "Redo")
