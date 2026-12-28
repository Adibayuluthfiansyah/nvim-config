local M = {}
local markers = {
  "package.json",
  "pyproject.toml",
  "setup.py",
  "requirements.txt",
  "go.mod",
  "go.work",
  "Cargo.toml",
  "composer.json",
  "CMakeLists.txt",
  "Makefile",
}
M.root_markers = vim.list_extend({ ".git" }, markers)
local locks = {
  { "pnpm-lock.yaml", "pnpm" },
  { "yarn.lock", "yarn" },
  { "bun.lock", "bun" },
  { "bun.lockb", "bun" },
  { "package-lock.json", "npm" },
}

local function find(dir, stop, names)
  while dir do
    for _, name in ipairs(names) do
      if vim.uv.fs_stat(dir .. "/" .. name) then
        return dir, name
      end
    end
    if dir == stop or dir == vim.fs.dirname(dir) then
      break
    end
    dir = vim.fs.dirname(dir)
  end
end

local function manifest(dir)
  local path = dir .. "/package.json"
  local stat = vim.uv.fs_stat(path)
  if not stat then
    return {}
  end
  if stat.type == "file" and stat.size <= 1024 * 1024 then
    local ok, data = pcall(function()
      return vim.json.decode(table.concat(vim.fn.readfile(path), "\n"))
    end)
    if ok and type(data) == "table" then
      return data
    end
  end
  return {}, "Cannot read package.json (invalid or over 1 MiB)"
end

local function manager(dir, git, data)
  while dir do
    local name = type(data.packageManager) == "string" and data.packageManager:match("^([%w]+)")
    if vim.tbl_contains({ "pnpm", "yarn", "npm", "bun" }, name) then
      return name
    end
    for _, lock in ipairs(locks) do
      if vim.uv.fs_stat(dir .. "/" .. lock[1]) then
        return lock[2]
      end
    end
    if dir == git or dir == vim.fs.dirname(dir) then
      break
    end
    dir = vim.fs.dirname(dir)
    data = manifest(dir)
  end
  return "npm"
end

local function cargo_workspace(dir, git)
  while dir do
    local file = dir .. "/Cargo.toml"
    local stat = vim.uv.fs_stat(file)
    if stat and stat.type == "file" and stat.size < 1024 * 1024 then
      local ok, lines = pcall(vim.fn.readfile, file)
      if ok then
        for _, line in ipairs(lines) do
          if line:match("^%s*%[workspace%]") then
            return dir
          end
        end
      end
    end
    if dir == git or dir == vim.fs.dirname(dir) then
      break
    end
    dir = vim.fs.dirname(dir)
  end
end

function M.detect(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  local file = vim.api.nvim_buf_get_name(buf)
  local dir = vim.fn.getcwd()
  if file ~= "" and vim.bo[buf].buftype == "" then
    local path = vim.uv.fs_realpath(file) or file
    dir = vim.fn.isdirectory(path) == 1 and path or vim.fs.dirname(path)
    dir = vim.uv.fs_realpath(dir) or dir
  end
  local git = vim.fs.root(dir, ".git")
  local root, marker = find(dir, git, markers)
  root = root or (file ~= "" and LazyVim.root({ buf = buf })) or git or dir
  local env, bin = find(root, git, { ".venv/bin/python", "venv/bin/python" })
  local python = env and env .. "/" .. bin or "python3"
  local commands = {}
  local info = { root = root, git = git, marker = marker, python = python }
  if marker == "package.json" then
    local data, err = manifest(root)
    info.error = err
    local pm = manager(root, git, data)
    info.manager = pm
    local scripts = type(data.scripts) == "table" and data.scripts or {}
    for _, key in ipairs({ "dev", "start", "build", "test", "lint", "format" }) do
      if type(scripts[key]) == "string" then
        local name = (key == "start" or key == "dev") and "run" or key
        commands[name] = commands[name] or { pm, "run", key }
      end
    end
  elseif marker == "Cargo.toml" then
    commands = {
      run = { "cargo", "run" },
      build = { "cargo", "build" },
      test = { "cargo", "test" },
      lint = {
        "cargo",
        "clippy",
      },
    }
    info.workspace = cargo_workspace(root, git)
  elseif marker == "go.mod" or marker == "go.work" then
    commands = {
      run = { "go", "run", "." },
      build = { "go", "build", "./..." },
      test = { "go", "test", "./..." },
      lint = {
        "go",
        "vet",
        "./...",
      },
    }
  elseif marker == "CMakeLists.txt" then
    commands =
      { build = { "cmake", "--build", "build" }, test = { "ctest", "--test-dir", "build", "--output-on-failure" } }
  elseif marker == "composer.json" then
    commands.test = vim.fn.executable(root .. "/vendor/bin/phpunit") == 1 and { root .. "/vendor/bin/phpunit" }
      or { "composer", "run", "test" }
  elseif marker == "Makefile" then
    commands = { run = { "make", "run" }, build = { "make" }, test = { "make", "test" }, lint = { "make", "lint" } }
  elseif marker then
    local pytest = env and vim.fs.dirname(python) .. "/pytest"
    commands.test = pytest and vim.fn.executable(pytest) == 1 and { pytest } or { python, "-m", "unittest", "discover" }
  end
  if file ~= "" and vim.bo[buf].buftype == "" then
    local cmd = ({
      python = python,
      javascript = "node",
      typescript = "tsx",
      sh = "sh",
      bash = "bash",
      php = "php",
      ruby = "ruby",
      lua = "lua",
    })[vim.bo[buf].ft]
    if cmd then
      local localdir = cmd == "tsx" and find(root, git, { "node_modules/.bin/" .. cmd })
      commands.file = { localdir and localdir .. "/node_modules/.bin/" .. cmd or cmd, file }
    end
  end
  info.commands = commands
  return info
end

function M.linters(buf)
  local lint = require("lint")
  local names = lint._resolve_linter_by_ft(vim.bo[buf].ft)
  if #names == 0 then
    names = lint.linters_by_ft._ or {}
  end
  names = vim.list_extend(vim.list_extend({}, names), lint.linters_by_ft["*"] or {})
  local file = vim.api.nvim_buf_get_name(buf)
  local ctx = { filename = file, dirname = vim.fn.fnamemodify(file, ":h") }
  return vim.tbl_filter(function(id)
    local linter = lint.linters[id]
    return linter and not (type(linter) == "table" and linter.condition and not linter.condition(ctx))
  end, names)
end

return M
