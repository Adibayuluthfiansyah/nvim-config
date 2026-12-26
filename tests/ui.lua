local api = vim.api
local function run()
  api.nvim_exec_autocmds("User", { pattern = "VeryLazy", modeline = false })
  vim.wait(300)
  vim.o.columns = 76
  vim.o.lines = 24
  vim.cmd.edit(vim.fn.tempname() .. "-notifications-and-performance-settings.lua")
  local cfg = require("lualine").get_config()
  local layout = require("snacks.picker.config").layout("vertical").layout
  assert(layout.min_height <= 20 and layout[3].win == "preview", "vertical picker overflows short screens")
  local branch = cfg.sections.lualine_b[1].fmt("版本版本版本版本版本版本")
  assert(vim.fn.strdisplaywidth(branch) <= 11, "wide branch: " .. branch)
  local tasks = require("config.tasks")
  assert(tasks.start("build", vim.fn.getcwd(), { "sleep", "4" }))
  require("lualine").refresh({ force = true })
  local bar = api.nvim_eval_statusline(vim.o.statusline, { maxwidth = 76 }).str
  assert(bar:find("build", 1, true) and bar:find(".lua", 1, true) and not bar:find("<", 1, true), bar)
  tasks.stop()
  assert(vim.wait(2000, function()
    return not tasks.running()
  end))
  local function preview_callbacks()
    local count = 0
    for _, ac in ipairs(api.nvim_get_autocmds({ event = { "BufLeave", "InsertEnter", "CursorMoved", "CursorMovedI" } })) do
      if type(ac.callback) == "function" and debug.getinfo(ac.callback, "S").source:match("config/folding.lua$") then
        count = count + 1
      end
    end
    return count
  end
  api.nvim_buf_set_lines(0, 0, -1, false, vim.fn["repeat"]({ "body" }, 40))
  vim.wo.foldmethod = "manual"
  vim.cmd("1,40fold")
  local initial = preview_callbacks()
  for _ = 1, 3 do
    require("config.folding").preview_fold()
  end
  local bound = preview_callbacks()
  api.nvim_exec_autocmds("CursorMoved", {})
  assert(
    bound == initial + 4 and preview_callbacks() == initial,
    "fold callbacks " .. bound .. " -> " .. preview_callbacks()
  )
  vim.cmd("colorscheme flexoki-light")
  vim.wait(120)
  local function brightness(rgb)
    local sum = 0.05
    for _, weight in ipairs({ 0.0722, 0.7152, 0.2126 }) do
      local v = (rgb % 256) / 255
      sum = sum + weight * (v <= 0.04045 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4)
      rgb = math.floor(rgb / 256)
    end
    return sum
  end
  local bg = api.nvim_get_hl(0, { name = "Normal", link = false }).bg
  for _, group in ipairs({ "Comment", "LineNr", "DiagnosticWarn", "FloatBorder" }) do
    local hl = api.nvim_get_hl(0, { name = group, link = false })
    local ratio = brightness(hl.bg or bg) / brightness(hl.fg)
    assert(ratio >= (group == "FloatBorder" and 3 or 4.5), group .. " contrast " .. ratio)
  end
  vim.cmd("colorscheme monokai-pro")
  local ws = require("config.workspaces")
  local win, buf = api.nvim_get_current_win(), api.nvim_get_current_buf()
  api.nvim_buf_set_lines(buf, 0, -1, false, { "a", "b", "c" })
  api.nvim_win_set_cursor(win, { 2, 0 })
  local cwd = vim.fn.getcwd()
  vim.cmd.vsplit()
  local split = api.nvim_get_current_win()
  for _, name in ipairs({ "docs", "focus", "debug" }) do
    ws[name]()
    vim.wait(180)
    if name == "debug" then
      for _, w in ipairs(api.nvim_list_wins()) do
        if vim.bo[api.nvim_win_get_buf(w)].ft == "dapui_scopes" then
          assert(api.nvim_win_get_width(w) <= 27, "DAP sidebar too wide")
        end
      end
    end
    ws.reset()
    vim.wait(150)
    assert(api.nvim_win_is_valid(win) and api.nvim_win_is_valid(split) and vim.bo[buf].modified)
    assert(vim.fn.getcwd() == cwd and api.nvim_win_get_cursor(win)[1] == 2)
  end
  local dap = require("dap")
  local status = dap.status
  dap.status = function()
    return "Stopped"
  end
  require("lualine").refresh({ force = true })
  dap.status = status
  assert(not api.nvim_eval_statusline(vim.o.statusline, { maxwidth = 76 }).str:find("Stopped"), "stale DAP status")
  vim.cmd.new()
  local term = api.nvim_get_current_buf()
  local job = vim.fn.jobstart({ "cat" }, { term = true })
  api.nvim_set_current_win(win)
  ws.docs()
  ws.reset()
  assert(api.nvim_buf_is_valid(term) and vim.fn.jobwait({ job }, 0)[1] == -1, "lost terminal")
  vim.fn.jobstop(job)
  io.stdout:write("PASS narrow status, task, DAP and split preservation\n")
end
local ok, err = xpcall(run, debug.traceback)
if not ok then
  io.stderr:write(err .. "\n")
end
vim.cmd(ok and "qa!" or "cq!")
