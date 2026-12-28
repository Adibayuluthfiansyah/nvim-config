local api = vim.api
local tmp = vim.fn.tempname()
vim.fn.mkdir(tmp .. "/src", "p")
vim.fn.mkdir(tmp .. "/.git", "p")
local failures = 0
local function check(name, condition)
  io.stdout:write((condition and "PASS " or "FAIL ") .. name .. "\n")
  if not condition then
    failures = failures + 1
  end
end

local function toggle(keys)
  vim.fn.maparg(" " .. keys, "n", false, true).callback()
end

local function change()
  api.nvim_exec_autocmds("TextChanged", { buffer = 0, modeline = false })
  vim.wait(80)
end

local function run()
  api.nvim_exec_autocmds("User", { pattern = "VeryLazy", modeline = false })
  vim.wait(300)
  vim.cmd.cd(tmp .. "/src")
  local rows = vim.fn["repeat"]({ "line" }, 4999)
  rows[1] = "color: #38bdf8"
  vim.fn.writefile(rows, "colors.css")
  vim.fn.writefile({ "small #38bdf8" }, "small.txt")
  vim.cmd.edit("small.txt")
  vim.wait(120)
  api.nvim_exec_autocmds("SafeState", { buffer = 0, modeline = false })
  check("idle editing buffer warms Blink", package.loaded["blink.cmp"] ~= nil)
  check("DAP waits for a debug action", not package.loaded.dap)
  check("Lua LS shutdown is bounded", vim.lsp.config.lua_ls.exit_timeout == 2000)
  local function active(id)
    local defaults = require("blink.cmp.config").sources.default
    return vim.tbl_contains(type(defaults) == "function" and defaults() or defaults, id)
  end
  check("no idle LSP providers", not active("lsp") and not active("copilot"))
  check("text keeps snippets and buffer", active("snippets") and active("buffer") and not active("dadbod"))
  check("path provider skips ordinary words", not active("path"))
  api.nvim_buf_set_lines(0, 0, 1, false, { "./project" })
  check("path provider activates for paths", active("path"))
  check(
    "Blink owns automatic signatures",
    require("blink.cmp.config").signature.enabled and vim.fn.exists("#noice_lsp_signature#TextChangedI") == 0
  )
  vim.cmd("edit! small.txt")
  check("Copilot stays unloaded after first file", not package.loaded.copilot)
  check("Trouble stays unloaded until requested", not package.loaded.trouble)
  local ns = api.nvim_get_namespaces()["nvim-highlight-colors"]
  local function has_color()
    return #api.nvim_buf_get_extmarks(0, ns, 0, -1, {}) > 0
  end
  check("plain text skips swatches", not has_color())
  vim.b.rice_colors = true
  change()
  check("plain text can opt in", has_color())
  local gs = require("gitsigns.config").config
  local smear = require("smear_cursor")
  check("full starts with cursor trail", smear.enabled)
  toggle("urp")
  check("lightweight pauses blame", gs.current_line_blame == false)
  check("lightweight pauses cursor trail", not smear.enabled)
  local kitty = vim.env.KITTY_WINDOW_ID
  vim.env.KITTY_WINDOW_ID = "1"
  toggle("urp")
  vim.env.KITTY_WINDOW_ID = kitty
  check("full restores cursor trail in Kitty", smear.enabled)
  check("full restores blame", gs.current_line_blame == true)
  local ws = require("config.workspaces")
  local win = api.nvim_get_current_win()
  toggle("urb")
  local replays = 0
  local id = api.nvim_create_autocmd("BufWinEnter", {
    buffer = 0,
    callback = function()
      replays = replays + 1
    end,
  })
  ws.studio()
  local explorer
  vim.wait(2000, function()
    explorer = Snacks.picker.get({ source = "explorer" })[1]
    return explorer and #explorer:items() > 0
  end)
  check("Studio uses project root", explorer and explorer:cwd() == tmp)
  check("Studio avoids replaying file events", replays == 0)
  check("Studio preserves disabled breadcrumbs", vim.g.rice_breadcrumbs == false and vim.wo[win].winbar == "")
  api.nvim_del_autocmd(id)
  ws.reset()
  vim.wait(120)
  api.nvim_set_current_win(win)
  toggle("urb")
  vim.fn.writefile({ "# Notes" }, "notes.md")
  vim.cmd.edit("notes.md")
  vim.wait(150)
  toggle("urm")
  local md = require("render-markdown")
  local notes = api.nvim_get_current_buf()
  ws.docs()
  check("Docs renders only the active Markdown buffer", md.get(notes) and not md.get())
  ws.reset()
  check("Docs restores disabled renderer", not md.get() and not md.get(notes))
  toggle("urm")
  vim.cmd.edit("colors.css")
  vim.cmd.redraw()
  change()
  local sat = require("satellite.view")
  check("CSS swatch below 5000", has_color())
  local late = require("nvim-highlight-colors.utils").highlight_lsp_document_color
  check("scrollbar below 5000", sat.enabled())
  check("no background Satellite search", not package.loaded["satellite.handlers.search"])
  api.nvim_buf_set_lines(0, -1, -1, false, { "extra" })
  change()
  check("swatches and scrollbar pause at 5000", not has_color() and not sat.enabled())
  late(
    {
      {
        color = { red = 1, green = 0, blue = 0, alpha = 1 },
        range = { start = { line = 0, character = 7 }, ["end"] = { character = 14 } },
      },
    },
    api.nvim_get_current_buf(),
    ns,
    {},
    { render = "virtual", virtual_symbol = "■", virtual_symbol_prefix = "", virtual_symbol_suffix = "" }
  )
  check("late color response stays hidden", not has_color())
  check(
    "large status and reduced motion",
    require("config.performance").label() == "Large" and vim.b.minianimate_disable
  )
  toggle("urv")
  toggle("urv")
  vim.wait(100)
  check("manual enable respects auto-pause", not sat.enabled())
  vim.cmd.tabedit("small.txt")
  vim.wait(120)
  check("small tab resumes scrollbar", sat.enabled())
  vim.cmd.tabclose()
  vim.wait(120)
  check("return to large tab pauses scrollbar", not sat.enabled())
  vim.cmd.vsplit("small.txt")
  vim.wait(120)
  check("mixed split resumes scrollbar", sat.enabled())
  vim.cmd.close()
  vim.wait(120)
  check("closing split pauses again", not sat.enabled())
  toggle("urv")
  api.nvim_buf_set_lines(0, -2, -1, false, {})
  change()
  check("shrink restores color and preserves manual off", has_color() and not sat.enabled())
  toggle("urv")
  check("motion returns on shrink", not vim.b.minianimate_disable)
  vim.bo.filetype = "lua"
  api.nvim_buf_set_lines(0, 1000, -1, false, {})
  change()
  check("normal swatches pause at 1000", not has_color())
  api.nvim_buf_set_lines(0, 999, -1, false, {})
  change()
  check("normal swatches return at 999", has_color())
  vim.cmd("edit! small.txt")
  vim.fn.writefile({ "#!/bin/sh", "if then" }, "broken.sh")
  vim.cmd.edit("broken.sh")
  local seen = vim.wait(4000, function()
    return #vim.diagnostic.get(0) > 0
  end)
  check("shell reports broken syntax", seen)
  api.nvim_buf_set_lines(0, 1, -1, false, { "echo ok" })
  vim.cmd.write()
  vim.wait(350)
  check("shell clears fixed syntax", seen and #vim.diagnostic.get(0) == 0)
  vim.fn.writefile({ ("x"):rep(2000) }, "minified.txt")
  vim.cmd.edit("minified.txt")
  api.nvim_exec_autocmds("InsertEnter", { buffer = 0, modeline = false })
  vim.wait(250)
  check("Huge skips completion", not require("blink.cmp.config").enabled())
  check("Huge does not start Copilot", not package.loaded.copilot)
end

local ok, err = xpcall(run, debug.traceback)
vim.cmd.cd(vim.fn.stdpath("config"))
vim.fn.delete(tmp, "rf")
if not ok then
  io.stderr:write(err .. "\n")
end
vim.cmd(ok and failures == 0 and "qa!" or "cquit 1")
