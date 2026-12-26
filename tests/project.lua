local api = vim.api
local dir = vim.fn.tempname() .. " space"
local function run()
  api.nvim_exec_autocmds("User", { pattern = "VeryLazy", modeline = false })
  vim.wait(200)
  local root = dir .. "/app"
  vim.fn.mkdir(root .. "/src", "p")
  vim.fn.mkdir(dir .. "/.git", "p")
  vim.cmd.cd(dir)
  vim.fn.writefile({ "test" }, root .. "/src/example.txt")
  vim.cmd.edit(root .. "/src/example.txt")
  vim.fn.writefile({ [[{"scripts":{"start":"touch unauthorized","build":"echo ok"}}]] }, root .. "/package.json")
  vim.fn.writefile({}, dir .. "/pnpm-lock.yaml")
  local project = require("config.project")
  local info = project.detect()
  assert(info.root == root and info.git == dir and info.manager == "pnpm", vim.inspect(info))
  assert(info.commands.run[2] == "run" and info.commands.build[3] == "build")
  assert(vim.fn.filereadable(root .. "/unauthorized") == 0)
  vim.fn.writefile({ '{"packageManager":"yarn@4.0.0"}' }, root .. "/package.json")
  assert(project.detect().manager == "yarn")
  for lock, pm in pairs({ ["bun.lock"] = "bun", ["package-lock.json"] = "npm" }) do
    vim.fn.writefile({ "{}" }, root .. "/package.json")
    vim.fn.writefile({}, root .. "/" .. lock)
    assert(project.detect().manager == pm)
    vim.fn.delete(root .. "/" .. lock)
  end
  vim.fn.writefile({ "{" }, root .. "/package.json")
  assert(project.detect().error)
  vim.fn.delete(root .. "/package.json")
  for _, f in ipairs({ "go.mod", "Cargo.toml", "CMakeLists.txt", "composer.json", "pyproject.toml" }) do
    vim.fn.writefile({}, root .. "/" .. f)
    assert(project.detect().root == root and project.detect().marker == f)
    vim.fn.delete(root .. "/" .. f)
  end
  vim.fn.writefile({ "[workspace]" }, dir .. "/Cargo.toml")
  vim.fn.writefile({ "[package]" }, root .. "/Cargo.toml")
  assert(project.detect().workspace == dir, "missing Cargo workspace")
  vim.fn.delete(dir .. "/Cargo.toml")
  vim.fn.delete(root .. "/Cargo.toml")
  vim.fn.mkdir(root .. "/.venv/bin", "p")
  vim.fn.writefile({ "#!/bin/sh", "exit 0" }, root .. "/.venv/bin/python")
  vim.fn.setfperm(root .. "/.venv/bin/python", "rwx------")
  vim.fn.writefile({}, root .. "/pyproject.toml")
  assert(project.detect().python == root .. "/.venv/bin/python")
  vim.fn.delete(root .. "/pyproject.toml")
  local function make(line)
    vim.fn.writefile({ "build:", "\t@" .. line }, root .. "/Makefile")
  end
  make("echo compiled")
  local tasks = require("config.tasks")
  local function done(code)
    assert(
      vim.wait(4500, function()
        return not tasks.running()
      end),
      "task timeout"
    )
    assert(tasks.last().code == code, vim.inspect(tasks.last()))
  end
  assert(tasks.run("build"))
  done(0)
  assert(table.concat(tasks.last().lines):find("compiled"))
  make("echo 'src/example.txt:1:2: error: deliberate' >&2 && exit 2")
  assert(tasks.run("again"))
  done(2)
  local qf = vim.fn.getqflist()
  assert(
    qf[1] and qf[1].lnum == 1 and api.nvim_buf_get_name(qf[1].bufnr) == root .. "/src/example.txt",
    vim.inspect(qf)
  )
  make("echo fixed")
  assert(tasks.run("again"))
  done(0)
  assert(#vim.fn.getqflist() == 0, "stale quickfix")
  assert(tasks.start("noisy", root, { "sh", "-c", "seq 2000 && printf end" }))
  done(0)
  assert(#tasks.last().lines == 2000 and tasks.last().truncated, "uncapped final line")
  make("sleep 25")
  assert(tasks.run("build"))
  vim.wait(200)
  assert(tasks.running() and not tasks.run("build"))
  tasks.stop()
  assert(vim.wait(4000, function()
    return not tasks.running()
  end) and tasks.last().cancelled)
  assert(not tasks.start("missing", root, { "horizon-nonexistent-command" }))
  vim.cmd.enew()
  vim.cmd.cd(dir)
  assert(not tasks.run("again"))
  vim.bo.filetype = "markdown"
  assert(not tasks.run("lint"), "empty Markdown lint configuration reported success")
  assert(
    vim.fn.maparg(" rr", "n", false, true).desc and vim.fn.maparg(" p", "n", false, true).desc == "Open Yank History"
  )
  io.stdout:write("PASS project, detection, task execution, failure, quickfix, cancellation, isolation and shortcuts\n")
end
local ok, err = xpcall(run, debug.traceback)
vim.cmd.cd(vim.fn.stdpath("config"))
vim.fn.delete(dir, "rf")
if not ok then
  io.stderr:write(err .. "\n")
end
vim.cmd(ok and "qa!" or "cq!")
