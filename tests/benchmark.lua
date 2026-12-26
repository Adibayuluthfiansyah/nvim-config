local api = vim.api
local now = vim.uv.hrtime
local dir = vim.fn.tempname()
local large = vim.env.NVIM_BENCH_LARGE == "1"
local immediate = vim.env.NVIM_BENCH_IMMEDIATE == "1"
local output = assert(vim.env.NVIM_BENCH_LOG, "Set NVIM_BENCH_LOG to a new output file")
local function record(result)
  assert(vim.fn.writefile({ vim.json.encode(result) }, output, "a") == 0)
end

local function measure(action, iteration, fn)
  vim.v.errmsg = ""
  local start = now()
  fn()
  vim.cmd.redraw()
  local ms = (now() - start) / 1e6
  assert(vim.v.errmsg == "", vim.v.errmsg)
  record({ action = action, iteration = iteration, ms = ms })
end

local function run()
  record({
    config = vim.fn.stdpath("config"),
    large = large,
    immediate = immediate,
    version = tostring(vim.version()),
    schema = 5,
    profile = vim.env.NVIM_RICE_PROFILE or "full",
    columns = vim.o.columns,
    rows = vim.o.lines,
    startup_ms = require("lazy").stats().startuptime,
  })
  vim.fn.mkdir(dir .. "/.git", "p")
  vim.cmd.cd(dir)
  for _, count in ipairs({ 120, 18000 }) do
    local rows = {}
    for i = 1, count do
      rows[i] = "sample " .. i .. " #38bdf8"
    end
    vim.fn.writefile(rows, count .. ".txt")
  end
  for i = 1, large and 100 or 1 do
    local project = "packages/module" .. i
    vim.fn.mkdir(project, "p")
    for n = 1, 120 do
      assert(vim.fn.writefile({ "sample " .. n }, project .. "/item" .. n .. ".txt") == 0)
    end
  end
  vim.fn.writefile({ "BENCHMARK_UNIQUE_MATCH" }, "target.txt")
  vim.fn.writefile({ "#!/bin/sh", "echo ok" }, "save.sh")
  vim.cmd.edit("120.txt")
  vim.wait(200)
  for i = 1, 6 do
    for _, count in ipairs({ 18000, 120 }) do
      measure("edit_" .. count, i, function()
        vim.cmd.edit(count .. ".txt")
        assert(api.nvim_buf_line_count(0) == count)
      end)
      vim.wait(100)
    end
  end
  for i = 1, 5 do
    local picker
    measure("grep_result", i, function()
      picker = Snacks.picker.grep({ cwd = dir, search = "BENCHMARK_UNIQUE_MATCH" })
      assert(
        vim.wait(4000, function()
          if picker.closed or not picker.list.win:buf_valid() then
            return false
          end
          local lines = api.nvim_buf_get_lines(picker.list.win.buf, 0, -1, false)
          return table.concat(lines, " "):find("target.txt", 1, true) ~= nil
        end, 5),
        "grep did not display target.txt"
      )
    end)
    picker:close()
    vim.wait(150)
  end
  vim.cmd.edit("save.sh")
  vim.wait(250)
  for i = 1, 6 do
    api.nvim_buf_set_lines(0, 1, -1, false, { "echo     value" .. i })
    measure("save_shfmt", i, function()
      vim.cmd("silent write")
    end)
    assert(vim.fn.readfile("save.sh")[2] == "echo value" .. i, "expected shfmt output")
    vim.wait(100)
  end
  vim.cmd.enew()
  api.nvim_buf_set_lines(0, 0, -1, false, { "HorizonCompletionSample", "" })
  api.nvim_win_set_cursor(0, { 1, 0 })
end

local finished = false
local function finish(err)
  if finished then
    return
  end
  finished = true
  if err then
    record({ failure = err })
  else
    record({ complete = true })
  end
  vim.cmd.cd(vim.fn.stdpath("config"))
  vim.fn.delete(dir, "rf")
  vim.cmd(err and "cquit 1" or "qa!")
end

local prefix = ("HorizonComp "):rep(9) .. "HorizonComp"

local function accept_completion()
  local cmp = package.loaded["blink.cmp"]
  if not (cmp and package.loaded.copilot and package.loaded.copilot.setup_done) then
    return finish("Completion plugins did not load")
  end
  for index, item in ipairs(cmp.get_items()) do
    if item.label == "HorizonCompletionSample" and cmp.is_menu_visible() then
      cmp.accept({ index = index })
      vim.defer_fn(function()
        if vim.fn.getline(".") ~= prefix:gsub("HorizonComp$", item.label) then
          return finish("Completion was not applied")
        end
        finish()
      end, 300)
      return
    end
  end
  finish("Missing buffer completion")
end

local function type_prefix()
  local i, start, changed = 0, nil, nil
  local ready = package.loaded["blink.cmp"] ~= nil
  assert(api.nvim_buf_attach(0, false, {
    on_lines = function()
      if start and not changed then
        changed = now()
      end
    end,
  }))
  local function send()
    i = i + 1
    changed = nil
    local id
    id = api.nvim_create_autocmd({ "TextChangedI", "TextChangedP" }, {
      buffer = 0,
      callback = function()
        if not start or finished or not changed then
          return
        end
        local sent, event = start, now()
        start = nil
        vim.schedule(function()
          local dispatched = now()
          api.nvim_del_autocmd(id)
          if vim.fn.getline(".") ~= prefix:sub(1, i) then
            return finish("Unexpected completion input at " .. i)
          end
          record({
            action = "input_to_change",
            iteration = i,
            ms = (event - sent) / 1e6,
            buffer_ms = (changed - sent) / 1e6,
            dispatch_ms = (dispatched - sent) / 1e6,
            blink_ready = ready,
          })
          if i < #prefix then
            vim.defer_fn(send, 32)
          else
            vim.defer_fn(accept_completion, 600)
          end
        end)
      end,
    })
    start = now()
    api.nvim_input((i == 1 and "i" or "") .. prefix:sub(i, i))
  end
  send()
end

vim.defer_fn(function()
  local ok, err = xpcall(run, debug.traceback)
  if not ok then
    return finish(err)
  end
  vim.defer_fn(function()
    if not finished then
      finish("Insert-mode benchmark timed out")
    end
  end, 10000)
  api.nvim_input("j")
  vim.defer_fn(type_prefix, immediate and 10 or vim.o.updatetime + 200)
end, 1500)
