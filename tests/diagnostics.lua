local api = vim.api
local function run()
  local path = vim.fn.tempname() .. ".txt"
  api.nvim_buf_set_name(0, path)
  local buf = api.nvim_get_current_buf()
  local ns = api.nvim_create_namespace("neotest")
  local client = {
    listeners = {},
    get_position = function()
      return {
        data = function()
          return { type = "test", path = path }
        end,
        closest_value_for = function()
          return { 1 }
        end,
      }
    end,
  }
  require("config.test_diagnostics")(client)
  local listener = client.listeners
  local results = {
    one = { errors = { { line = 0, message = "one" }, { line = 42, message = "past EOF" }, { message = "default" } } },
    two = { errors = { { line = 2, message = "two" } } },
  }
  local current = results
  client.get_results = function()
    return current
  end
  local original = vim.deepcopy(results)
  local function count(n)
    local items = vim.diagnostic.get(buf, { namespace = ns })
    assert(#items == n, vim.inspect(items))
  end
  api.nvim_buf_set_lines(buf, 0, -1, false, { "a", "b", "c" })
  listener.run("adapter", "file", { "one", "two" })
  api.nvim_buf_set_lines(buf, 2, 3, false, { "d" })
  listener.results("adapter", results, true)
  count(2)
  listener.results("adapter", results, false)
  count(2)
  assert(vim.deep_equal(results, original))
  listener.run("adapter", "file", { "two" })
  current = {}
  listener.results("adapter", results, false)
  count(2)
  current = results
  listener.results("adapter", { two = results.two }, false)
  count(3)
  api.nvim_buf_set_lines(buf, 0, 1, false, { "e" })
  api.nvim_exec_autocmds("TextChanged", { buffer = buf })
  count(2)
  listener.run("adapter", "file", { "one" })
  count(1)
  api.nvim_buf_delete(buf, { force = true })
  listener.results("adapter", results, false)
  io.stdout:write("PASS mixed, partial, edited, rerun and unloaded diagnostics\n")
end
local ok, err = xpcall(run, debug.traceback)
if not ok then
  io.stderr:write(err .. "\n")
end
vim.cmd(ok and "qa!" or "cq!")
