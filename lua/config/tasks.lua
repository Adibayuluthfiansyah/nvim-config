local M = {}
local active, last, owned_list

function M.running()
  return active and active.name
end
function M.last()
  return last
end

local function notify(message, level)
  vim.notify(message, level or vim.log.levels.INFO, { title = "Tasks", id = "horizon_task" })
end

local function quickfix(task)
  local items = {}
  for _, line in ipairs(task.code ~= 0 and task.lines or {}) do
    local path, row, col, msg = line:match("^%s*(.-):(%d+):(%d+):%s*(.+)")
    if not path then
      path, row, msg = line:match("^%s*(.-):(%d+):%s*(.+)")
    end
    if path and path ~= "" then
      local name = path:sub(1, 1) == "/" and path or task.root .. "/" .. path
      items[#items + 1] = { filename = name, lnum = tonumber(row), col = tonumber(col) or 1, text = msg }
    end
  end
  local current = vim.fn.getqflist({ id = 0, changedtick = 0 })
  local replace = owned_list
    and owned_list.root == task.root
    and owned_list.name == task.name
    and vim.deep_equal(owned_list.state, current)
  if #items > 0 or replace then
    vim.fn.setqflist({}, replace and "r" or " ", { title = "Task: " .. task.name, items = items })
    owned_list = { root = task.root, name = task.name, state = vim.fn.getqflist({ id = 0, changedtick = 0 }) }
  end
end

function M.start(name, root, argv)
  if active then
    notify("Stop " .. active.name .. " first", vim.log.levels.WARN)
    return false
  end
  if vim.fn.executable(argv[1]) ~= 1 then
    notify("Missing executable: " .. argv[1], vim.log.levels.ERROR)
    return false
  end
  local task = { name = name, root = root, lines = {} }
  local partial = {}
  local function append(line)
    if #task.lines < 2000 then
      table.insert(task.lines, line)
    else
      task.truncated = true
    end
  end
  local function output(_, data, stream)
    for i, line in ipairs(data) do
      if i > 1 then
        append(partial[stream])
      end
      local text = (i == 1 and partial[stream] or "") .. line
      if #text > 4096 then
        task.truncated = true
      end
      partial[stream] = text:sub(1, 4096)
    end
  end
  local ok, id = pcall(vim.fn.jobstart, argv, {
    cwd = root,
    stdin = "null",
    on_stdout = output,
    on_stderr = output,
    on_exit = function(_, code)
      if active ~= task then
        return
      end
      for _, line in pairs(partial) do
        if line ~= "" then
          append(line)
        end
      end
      task.code = code
      active = nil
      if not task.cancelled then
        quickfix(task)
      end
      notify(
        name .. (task.cancelled and " stopped" or " exited " .. code) .. " · SPC ro",
        not task.cancelled and code ~= 0 and vim.log.levels.ERROR or nil
      )
      vim.cmd.redrawstatus()
    end,
  })
  if not ok or id <= 0 then
    notify("Could not start " .. name .. " in " .. root, vim.log.levels.ERROR)
    return false
  end
  task.job = id
  active, last = task, task
  notify("Running " .. name .. " · SPC rs to stop")
  vim.cmd.redrawstatus()
  return true
end

function M.stop()
  if not active then
    notify("No task running")
    return
  end
  active.cancelled = true
  vim.fn.jobstop(active.job)
end

function M.output()
  if not last then
    notify("No task output")
    return
  end
  Snacks.notifier.hide("horizon_task")
  local lines = vim.list_extend(
    { last.root, last.name .. " · " .. (last.code and "exit " .. last.code or "running"), "" },
    last.lines
  )
  if last.truncated then
    table.insert(lines, "Output truncated")
  end
  Snacks.win({
    text = lines,
    title = " Task output ",
    border = "rounded",
    width = 0.85,
    height = 0.7,
    wo = { wrap = true },
  })
end

function M.run(name)
  local info = require("config.project").detect()
  if name == "again" then
    if not last or last.root ~= info.root then
      notify("No previous task for this project")
      return false
    end
    name = last.name
  end
  if name == "nearest" then
    require("neotest").run.run()
    return true
  end
  if name == "format" then
    LazyVim.format({ force = true })
    return true
  end
  if name == "lint" and not info.commands.lint then
    local names = require("config.project").linters(0)
    if #names == 0 then
      notify("No linter for " .. vim.bo.ft, vim.log.levels.WARN)
      return false
    end
    require("lint").try_lint(names)
    return true
  end
  local argv = info.commands[name]
  if not argv then
    notify(info.error or "No " .. name .. " task in " .. info.root, vim.log.levels.WARN)
    return false
  end
  if name == "file" and vim.bo.modified then
    notify("Save the file first", vim.log.levels.WARN)
    return false
  end
  return M.start(name, info.root, argv)
end

function M.pick()
  local info = require("config.project").detect()
  local items = {}
  for name, argv in pairs(info.commands) do
    if name ~= "format" then
      table.insert(items, { name = name, text = name .. "  " .. table.concat(argv, " ") })
    end
  end
  table.sort(items, function(a, b)
    return a.name < b.name
  end)
  for _, name in ipairs({ "nearest", "format", "lint" }) do
    if not info.commands[name] or name == "format" then
      table.insert(items, { name = name, text = name .. "  (buffer)" })
    end
  end
  Snacks.picker({
    title = "Tasks · " .. vim.fs.basename(info.root),
    items = items,
    format = "text",
    layout = { preset = "select" },
    confirm = function(picker, item)
      picker:close()
      if item then
        vim.schedule(function()
          M.run(item.name)
        end)
      end
    end,
  })
end

return M
