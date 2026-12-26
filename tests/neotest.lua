local api = vim.api
local dir = vim.fn.tempname()
local function run()
  vim.env.PYTHONDONTWRITEBYTECODE = "1"
  vim.fn.mkdir(dir .. "/.git", "p")
  vim.cmd.cd(dir)
  vim.fn.writefile({ "[project]", 'name = "sample"', 'version = "0.0.1"' }, "pyproject.toml")
  local lines = {
    "import time",
    "import unittest",
    "",
    "",
    "class TestSum(unittest.TestCase):",
    "    def test_sum(self):",
    "        time.sleep(0.45)",
    "        self.assertEqual(1 + 1, 3)",
  }
  vim.fn.writefile(lines, "test_sum.py")
  vim.cmd.edit("test_sum.py")
  local buf = api.nvim_get_current_buf()
  local ns = api.nvim_create_namespace("neotest")
  local nt = require("neotest")
  local function wait_for(status)
    assert(
      vim.wait(12000, function()
        for _, id in ipairs(nt.state.adapter_ids()) do
          if id:find("neotest-python", 1, true) and nt.state.status_counts(id)[status] == 1 then
            return true
          end
        end
      end, 20),
      "missing Python test status " .. status
    )
  end
  local function diagnostics()
    return vim.diagnostic.get(buf, { namespace = ns })
  end
  local function start()
    nt.run.run(vim.api.nvim_buf_get_name(buf))
    wait_for("running")
  end
  vim.v.errmsg = ""
  start()
  api.nvim_buf_set_lines(buf, -2, -1, false, { "        self.assertEqual(1 + 1, 2)" })
  wait_for("failed")
  vim.wait(400)
  assert(#diagnostics() == 0, "stale diagnostic inside buffer")
  io.stdout:write("PASS stale result after editing the assertion\n")
  api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.cmd("silent write")
  start()
  api.nvim_buf_set_lines(buf, 2, 3, false, {})
  wait_for("failed")
  vim.wait(400)
  assert(vim.v.errmsg == "", vim.v.errmsg)
  vim.api.nvim_buf_call(buf, function()
    vim.cmd("silent write")
  end)
  assert(#diagnostics() == 0, "stale diagnostic past EOF")
  io.stdout:write("PASS stale result after deleting a line\n")
  start()
  wait_for("failed")
  assert(
    vim.wait(3000, function()
      local d = diagnostics()[1]
      return d and d.lnum == api.nvim_buf_line_count(buf) - 1
    end),
    "expected a current failure on the last line"
  )
  if package.loaded["tiny-inline-diagnostic"] then
    local virtual = vim.diagnostic.config(nil, ns).virtual_text
    assert(virtual == false or (type(virtual) == "function" and not virtual(ns, buf)), "duplicate virtual text")
  end
  assert(not require("neotest.config").output.open_on_run, "test output obscures Trouble")
  assert(not require("neotest.config").status.virtual_text, "duplicate test status")
  io.stdout:write("PASS valid failure on last line\n")
  api.nvim_buf_set_lines(buf, -2, -1, false, { "        self.assertEqual(1 + 1, 2)" })
  vim.api.nvim_buf_call(buf, function()
    vim.cmd("silent write")
  end)
  local disk = vim.fn.readfile("test_sum.py")
  assert(disk[#disk] == "        self.assertEqual(1 + 1, 2)")
  start()
  wait_for("passed")
  vim.wait(300)
  assert(
    #diagnostics() == 0 and vim.v.errmsg == "",
    "unexpected error after fix " .. vim.v.errmsg .. vim.inspect(diagnostics())
  )
  io.stdout:write("PASS save, rerun and clear Python diagnostic\n")
end

api.nvim_exec_autocmds("User", { pattern = "VeryLazy", modeline = false })
vim.wait(300)
local ok, err = xpcall(run, debug.traceback)
vim.cmd.cd(vim.fn.stdpath("config"))
vim.fn.delete(dir, "rf")
if not ok then
  io.stderr:write(err .. "\n")
end
vim.cmd(ok and "qa!" or "cquit 1")
