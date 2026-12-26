local api = vim.api
local M = { bytes = 512 * 1024, long_line = 1000, large = 5000, colors = 1000 }

local color_types = {
  css = true,
  scss = true,
  sass = true,
  less = true,
  html = true,
  javascriptreact = true,
  typescriptreact = true,
  astro = true,
  svelte = true,
  vue = true,
}

function M.huge(buf)
  if vim.bo[buf].filetype == "bigfile" then
    return true
  end
  local lines = api.nvim_buf_line_count(buf)
  local size = api.nvim_buf_get_offset(buf, lines)
  return size > M.bytes or size > lines * (M.long_line + 1)
end

function M.large_buffer(buf)
  return api.nvim_buf_line_count(buf) >= M.large or M.huge(buf)
end

function M.skip_colors(buf)
  local ft = vim.bo[buf].filetype
  if (ft == "text" or ft == "log") and vim.b[buf].rice_colors ~= true then
    return true
  end
  return api.nvim_buf_line_count(buf) >= (color_types[ft] and M.large or M.colors) or M.huge(buf)
end

function M.label()
  if vim.bo.buftype ~= "" then
    return ""
  end
  if M.huge(0) then
    return "Huge"
  end
  if api.nvim_buf_line_count(0) >= M.large then
    return "Large"
  end
  if vim.g.rice_colors ~= false and vim.b.rice_swatches_skipped and api.nvim_buf_line_count(0) >= M.colors then
    return "Colors off"
  end
  return ""
end

local function large_only()
  local regular = false
  for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
    local buf = api.nvim_win_get_buf(win)
    if vim.bo[buf].buftype == "" and api.nvim_win_get_config(win).relative == "" then
      if not M.large_buffer(buf) then
        return false
      end
      regular = true
    end
  end
  return regular
end

function M.sync_scrollbar()
  local view = package.loaded["satellite.view"]
  if not view then
    return
  end
  local enabled = vim.g.rice_scrollbar ~= false and not M.focus and not large_only()
  if enabled ~= view.enabled() then
    vim.cmd(enabled and "SatelliteEnable" or "SatelliteDisable")
  end
end

local pending = false
local function schedule_sync()
  if pending then
    return
  end
  pending = true
  vim.schedule(function()
    pending = false
    M.sync_scrollbar()
  end)
end

local function update(buf)
  if vim.bo[buf].buftype ~= "" then
    return
  end
  local large = M.large_buffer(buf)
  local b = vim.b[buf]
  if b.rice_large == large then
    return
  end
  b.rice_large = large
  if large then
    if b.minianimate_disable == nil then
      b.minianimate_disable = true
      b.rice_paused_mini = true
    end
    if b.snacks_animate_indent == nil then
      b.snacks_animate_indent = false
      b.rice_paused_indent = true
    end
  else
    if b.rice_paused_mini then
      b.minianimate_disable, b.rice_paused_mini = nil, nil
    end
    if b.rice_paused_indent then
      b.snacks_animate_indent, b.rice_paused_indent = nil, nil
    end
  end
  schedule_sync()
end

function M.setup()
  local group = api.nvim_create_augroup("rice_performance", { clear = true })
  api.nvim_create_autocmd({ "BufWinEnter", "WinClosed", "TabEnter" }, {
    group = group,
    callback = function(ev)
      if ev.event == "BufWinEnter" then
        update(ev.buf)
      end
      schedule_sync()
    end,
  })
  api.nvim_create_autocmd({ "TextChanged", "InsertLeave", "FileType" }, {
    group = group,
    callback = function(ev)
      update(ev.buf)
    end,
  })
  for _, win in ipairs(api.nvim_list_wins()) do
    update(api.nvim_win_get_buf(win))
  end
  M.sync_scrollbar()
end

return M
