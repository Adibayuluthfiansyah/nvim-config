local function run()
  vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy" })
  vim.cmd.edit(vim.fn.stdpath("config") .. "/tests/benchmark.sh")
  vim.wait(400)
  vim.cmd("checkhealth horizon")
  local lines = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
  io.stdout:write(lines .. "\n")
  for _, word in ipairs({ "Project root", "benchmark.sh", "shfmt", "LSP", "Profile", "Test adapter", "DAP", "Linter" }) do
    assert(lines:find(word, 1, true), word)
  end
end
local ok, err = xpcall(run, debug.traceback)
if not ok then
  io.stderr:write(err .. "\n")
end
vim.cmd(ok and "qa!" or "cq!")
