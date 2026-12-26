local api = vim.api
local uv = vim.uv
local dir = vim.fn.tempname()
local count = tonumber(vim.env.NVIM_STRESS_ROUNDS) or 6

local function cpu()
  local usage = uv.getrusage()
  local function ms(time)
    return time.sec * 1000 + time.usec / 1000
  end
  return ms(usage.utime) + ms(usage.stime)
end

local function sample(stage, start, elapsed)
  local used = cpu() - start
  local duration = (uv.hrtime() - elapsed) / 1e6
  local active = 0
  uv.walk(function(handle)
    if handle:is_active() then
      active = active + 1
    end
  end)
  local pid = vim.fn.getpid()
  local children = ("/proc/%d/task/%d/children"):format(pid, pid)
  local state = {
    children = vim.fn.filereadable(children) == 1
        and vim.split(table.concat(vim.fn.readfile(children)), " ", { trimempty = true })
      or nil,
    stage = stage,
    elapsed_ms = duration,
    cpu_ms = used,
    rss_mib = uv.resident_set_memory() / 1048576,
    lua_mib = collectgarbage("count") / 1024,
    active = active,
    autocmds = #api.nvim_get_autocmds({}),
    windows = #api.nvim_list_wins(),
    buffers = #api.nvim_list_bufs(),
    pickers = #Snacks.picker.get(),
  }
  io.stdout:write(vim.json.encode(state) .. "\n")
  io.stdout:flush()
  return state
end

local function run()
  assert(count >= 1 and count <= 100 and count % 1 == 0)
  vim.fn.mkdir(dir .. "/.git", "p")
  vim.cmd.cd(dir)
  vim.fn.writefile({ "base" }, "base.txt")
  vim.cmd.edit("base.txt")
  local base = api.nvim_get_current_buf()
  local ws = require("config.workspaces")
  local function cycle(n)
    local file = "item" .. n .. ".txt"
    vim.fn.writefile({ "target " .. n }, file)
    vim.cmd.vsplit(file)
    local buf = api.nvim_get_current_buf()
    assert(buf ~= base and vim.fn.getline(1) == "target " .. n)
    ws.docs()
    ws.reset()
    vim.cmd.close()
    api.nvim_buf_delete(buf, {})
    assert(api.nvim_get_current_buf() == base)
    vim.wait(25)
    api.nvim_exec_autocmds("SafeState", { modeline = false })
  end
  vim.v.errmsg = ""
  local cancelled = Snacks.picker({
    title = "Cancel pending search",
    format = "text",
    finder = function(_, ctx)
      return function(add)
        add({ text = "first" })
        ctx.async:suspend()
      end
    end,
  })
  assert(vim.wait(2000, function()
    return #cancelled:items() > 0
  end))
  assert(cancelled.finder:running())
  cancelled:close()
  vim.wait(250)
  assert(vim.v.errmsg == "" and collectgarbage("isrunning"), "finder cleanup: " .. vim.v.errmsg)
  local function batch(offset)
    for i = 1, 10 do
      cycle(offset + i)
    end
    local picker = Snacks.picker.files({ cwd = dir })
    assert(
      vim.wait(3000, function()
        return not picker.closed and #picker:items() > 0
      end),
      "picker returned no files"
    )
    picker:close()
    vim.wait(450)
    assert(vim.v.errmsg == "", vim.v.errmsg)
    api.nvim_exec_autocmds("SafeState", { modeline = false })
    collectgarbage("collect")
  end
  batch(0)
  local function idle(stage)
    local start, time = cpu(), uv.hrtime()
    vim.wait(1000)
    collectgarbage("collect")
    return sample(stage, start, time)
  end
  local initial = idle("idle")
  for round = 1, count do
    local start, time = cpu(), uv.hrtime()
    batch(round * 10)
    local state = sample(round * 10, start, time)
    assert(state.windows == initial.windows and state.pickers == 0, "workspace did not close")
    assert(ws.current() == "default" and api.nvim_get_current_buf() == base, "lost base buffer")
  end
  if vim.env.NVIM_STRESS_MANY == "1" then
    local buffers = {}
    local start, time = cpu(), uv.hrtime()
    for i = 1, 120 do
      local file = "bulk" .. i .. ".txt"
      vim.fn.writefile({ "buffer " .. i }, file)
      vim.cmd.edit(file)
      buffers[i] = api.nvim_get_current_buf()
      if i % 30 == 0 then
        sample("open" .. i, start, time)
      end
    end
    vim.cmd.buffer(base)
    for _, buf in ipairs(buffers) do
      api.nvim_buf_delete(buf, {})
    end
    vim.wait(500)
    api.nvim_exec_autocmds("SafeState", { modeline = false })
  end
  local final = idle("recovery")
  assert(final.buffers == initial.buffers, "unexpected buffers after recovery")
  assert(final.active <= initial.active, "extra active handles after recovery")
  assert(final.autocmds <= initial.autocmds, "extra autocommands after recovery")
end

api.nvim_exec_autocmds("User", { pattern = "VeryLazy", modeline = false })
vim.wait(400)
local ok, err = xpcall(run, debug.traceback)
vim.cmd.cd(vim.fn.stdpath("config"))
vim.fn.delete(dir, "rf")
if not ok then
  io.stderr:write(err .. "\n")
end
vim.cmd(ok and "qa!" or "cquit 1")
