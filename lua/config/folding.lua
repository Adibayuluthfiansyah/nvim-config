-- Native Neovim 0.12 Treesitter/LSP folding with compact fold summaries and floating preview.
local M = {}
local preview_state = { win = nil, buf = nil }
local preview_group = vim.api.nvim_create_augroup("horizon_fold_preview", { clear = true })

local function close_preview()
  vim.api.nvim_clear_autocmds({ group = preview_group })
  if preview_state.win and vim.api.nvim_win_is_valid(preview_state.win) then
    pcall(vim.api.nvim_win_close, preview_state.win, true)
  end
  if preview_state.buf and vim.api.nvim_buf_is_valid(preview_state.buf) then
    pcall(vim.api.nvim_buf_delete, preview_state.buf, { force = true })
  end
  preview_state.win = nil
  preview_state.buf = nil
end

function M.foldtext()
  local start_line = vim.v.foldstart
  local end_line = vim.v.foldend
  local count = end_line - start_line + 1
  local line = vim.fn.getline(start_line):gsub("\t", string.rep(" ", vim.bo.tabstop))
  local max_len = math.max(20, vim.fn.winwidth(0) - 24)
  if vim.fn.strdisplaywidth(line) > max_len then
    line = vim.fn.strcharpart(line, 0, max_len - 1) .. "…"
  end
  return string.format("%s   󰁂 %d lines ", line, count)
end

function M.preview_fold()
  close_preview()
  local line = vim.fn.line(".")
  local fold_start = vim.fn.foldclosed(line)
  if fold_start == -1 then
    vim.notify("No closed fold under cursor", vim.log.levels.INFO)
    return
  end
  local fold_end = vim.fn.foldclosedend(line)
  local lines = vim.api.nvim_buf_get_lines(0, fold_start - 1, math.min(fold_end, fold_start + 29), false)
  if fold_end - fold_start + 1 > 30 then
    lines[#lines + 1] = string.format("… (%d more lines)", fold_end - fold_start - 29)
  end
  local ft = vim.bo.filetype
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].filetype = ft
  vim.bo[buf].modifiable = false

  local width = 20
  for _, l in ipairs(lines) do
    width = math.max(width, math.min(vim.fn.strdisplaywidth(l) + 2, math.floor(vim.o.columns * 0.75)))
  end
  local height = math.min(#lines, 24, math.max(1, math.floor(vim.o.lines * 0.6)))
  local win = vim.api.nvim_open_win(buf, false, {
    relative = "cursor",
    row = 1,
    col = 0,
    width = width,
    height = height,
    style = "minimal",
    border = "rounded",
    title = string.format(" Fold Preview (%d lines) ", fold_end - fold_start + 1),
    title_pos = "center",
  })
  vim.wo[win].winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder"
  preview_state.win = win
  preview_state.buf = buf

  vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "BufLeave", "InsertEnter" }, {
    group = preview_group,
    callback = close_preview,
  })
end

function M.setup()
  vim.opt.foldcolumn = "1"
  vim.opt.foldlevel = 99
  vim.opt.foldlevelstart = 99
  vim.opt.foldenable = true
  vim.opt.fillchars:append({ fold = " ", foldopen = "", foldclose = "", foldsep = " " })
  vim.opt.foldtext = "v:lua.require('config.folding').foldtext()"

  local function attach_folds(buf)
    if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype ~= "" or vim.bo[buf].filetype == "bigfile" then
      return
    end
    if require("config.performance").huge(buf) then
      for _, win in ipairs(vim.fn.win_findbuf(buf)) do
        vim.wo[win].foldmethod = "manual"
      end
      return
    end
    for _, win in ipairs(vim.fn.win_findbuf(buf)) do
      local ok, parser = pcall(vim.treesitter.get_parser, buf)
      local has_ts = ok and parser ~= nil
      vim.wo[win].foldmethod = has_ts and "expr" or "indent"
      if has_ts then
        vim.wo[win].foldexpr = "v:lua.vim.treesitter.foldexpr()"
      end
    end
  end

  vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter" }, {
    group = vim.api.nvim_create_augroup("rice_folding", { clear = true }),
    callback = function(ev)
      attach_folds(ev.buf)
    end,
  })

  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    attach_folds(buf)
  end

  vim.keymap.set("n", "zK", M.preview_fold, { desc = "Preview closed fold" })
end

return M
