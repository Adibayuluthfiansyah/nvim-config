-- Permanent zero-dependency regression suite for MORN1NGST4R Event Horizon V5.
-- Run safely in isolation:
--   XDG_STATE_HOME=/tmp/nvim-reg-s XDG_CACHE_HOME=/tmp/nvim-reg-c \
--     nvim --headless -c "luafile tests/regression.lua"

local pass, fail = 0, 0
local lines = {}

local function check(name, cond, detail)
  if cond then
    pass = pass + 1
    lines[#lines + 1] = string.format("PASS  %-44s %s", name, detail or "")
  else
    fail = fail + 1
    lines[#lines + 1] = string.format("FAIL  %-44s %s", name, detail or "")
  end
end

vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy", modeline = false })
vim.wait(300)

local tmp = vim.fn.tempname()
vim.fn.mkdir(tmp, "p")

local function cleanup()
  pcall(vim.fn.delete, tmp, "rf")
end

local ok_run, err_run = xpcall(function()
  -- Create disposable fixtures
  local small_lua = tmp .. "/small.lua"
  vim.fn.writefile({ "local function add(a, b)", "  return a + b", "end", "return add(1, 2)" }, small_lua)
  local line32 = 'local x = "0123456789abcdef012"\n'
  local f511 = tmp .. "/f511k.lua"
  local f512 = tmp .. "/f512k.lua"
  local f513 = tmp .. "/f513k.lua"
  local flong = tmp .. "/longline.txt"
  local function write_bytes(path, target)
    local fd = assert(io.open(path, "wb"))
    local n = math.floor(target / #line32)
    fd:write(line32:rep(n))
    local rem = target - n * #line32
    if rem > 0 then
      fd:write(("a"):rep(rem))
    end
    fd:close()
  end
  write_bytes(f511, 511 * 1024)
  write_bytes(f512, 512 * 1024)
  write_bytes(f513, 513 * 1024)
  local fd = assert(io.open(flong, "wb"))
  fd:write(("x"):rep(200000) .. "\n")
  fd:close()

  -- 1. Lazy loading & netrw
  check("netrw_disabled", vim.fn.exists(":Explore") == 0, "exists=" .. tostring(vim.fn.exists(":Explore")))

  -- 2. Bigfile boundaries (511 / 512 / 513 KiB + single long line) & MatchParen recovery
  vim.cmd("edit " .. vim.fn.fnameescape(small_lua))
  vim.wait(80)
  check("copilot_unloaded_after_lua_open", package.loaded.copilot == nil, "expected deferred loading")
  pcall(vim.cmd, "silent! DoMatchParen")
  local mp_initial = #(vim.api.nvim_get_autocmds({ group = "matchparen" })) > 0

  vim.cmd("edit " .. vim.fn.fnameescape(f511))
  vim.wait(50)
  check("bigfile_511k_normal", vim.bo.filetype == "lua", "ft=" .. vim.bo.filetype)

  vim.cmd("edit " .. vim.fn.fnameescape(f512))
  vim.wait(50)
  check("bigfile_512k_exact_normal", vim.bo.filetype == "lua", "ft=" .. vim.bo.filetype)

  vim.cmd("edit " .. vim.fn.fnameescape(f513))
  vim.wait(50)
  check("bigfile_513k_triggers_bigfile", vim.bo.filetype == "bigfile" and vim.wo.foldmethod == "manual", "ft=" .. vim.bo.filetype)

  -- Split with bigfile + normal buffer simultaneously: matchparen must stay off while bigfile is visible
  vim.cmd("vsplit " .. vim.fn.fnameescape(small_lua))
  vim.wait(50)
  local mp_with_bf_split = #(vim.api.nvim_get_autocmds({ group = "matchparen" })) > 0
  check("matchparen_stays_off_with_bigfile_split", not mp_with_bf_split, "active=" .. tostring(mp_with_bf_split))

  -- Close bigfile split, re-enter small buffer: matchparen must recover
  vim.cmd("only")
  vim.cmd("edit " .. vim.fn.fnameescape(small_lua))
  vim.wait(50)
  local mp_after_close = #(vim.api.nvim_get_autocmds({ group = "matchparen" })) > 0
  check("matchparen_restored_after_bigfile_closed", (not mp_initial) or mp_after_close, "restored=" .. tostring(mp_after_close))

  -- User-disabled MatchParen must NOT be re-enabled by BufEnter
  pcall(vim.cmd, "silent! NoMatchParen")
  vim.cmd("enew")
  vim.cmd("edit " .. vim.fn.fnameescape(small_lua))
  vim.wait(50)
  local mp_user_off = #(vim.api.nvim_get_autocmds({ group = "matchparen" })) > 0
  check("matchparen_respects_user_disable", not mp_user_off, "active=" .. tostring(mp_user_off))
  pcall(vim.cmd, "silent! DoMatchParen")

  vim.cmd("edit " .. vim.fn.fnameescape(flong))
  vim.wait(50)
  check("bigfile_longline_triggers_bigfile", vim.bo.filetype == "bigfile", "ft=" .. vim.bo.filetype)
  vim.cmd("edit " .. vim.fn.fnameescape(small_lua))

  -- 3. Focus Workspace guard against floating/prompt windows
  local ws = require("config.workspaces")
  local fbuf = vim.api.nvim_create_buf(false, true)
  vim.bo[fbuf].buftype = "prompt"
  local fwin = vim.api.nvim_open_win(fbuf, true, { relative = "editor", row = 2, col = 2, width = 28, height = 3 })
  ws.focus()
  vim.wait(100)
  local cbuf = vim.api.nvim_win_get_buf(vim.api.nvim_get_current_win())
  check("focus_guard_targets_code_buffer", vim.bo[cbuf].buftype == "" and vim.api.nvim_buf_get_name(cbuf) == small_lua, "buf=" .. vim.api.nvim_buf_get_name(cbuf))
  if vim.api.nvim_win_is_valid(fwin) then pcall(vim.api.nvim_win_close, fwin, true) end
  ws.reset()

  -- 4. Workspace lifecycle & bounded autocmd growth (20 post-warmup cycles)
  -- Warm up exact transition path once so one-time lazy registrations settle before baseline ac0.
  ws.focus(); ws.docs(); ws.debug(); ws.reset()
  vim.wait(80)
  vim.api.nvim_exec_autocmds("SafeState", { modeline = false })

  check("blink_warmup_complete", vim.wait(2000, function() return package.loaded["blink.cmp.completion"] ~= nil end), "completion initialized")

  local function dapui_ac_count()
    local ok, acs = pcall(vim.api.nvim_get_autocmds, { group = "DAPUIControls" })
    return (ok and acs) and #acs or 0
  end
  local function non_lsp_ac_count()
    local n = 0
    for _, a in ipairs(vim.api.nvim_get_autocmds({})) do
      local g = a.group_name or ""
      if not g:match("^nvim%.lsp") and not g:match("^lazyvim_lsp") and not g:match("TinyInlineDiagnostic") then
        n = n + 1
      end
    end
    return n
  end
  local ac0 = non_lsp_ac_count()
  local dc0 = dapui_ac_count()
  for _ = 1, 20 do
    ws.focus()
    ws.docs()
    ws.debug()
    ws.reset()
  end
  vim.wait(80)
  vim.api.nvim_exec_autocmds("SafeState", { modeline = false })
  local ac1 = non_lsp_ac_count()
  local dc1 = dapui_ac_count()
  check("workspace_20cycles_dapui_autocmds_bounded", (dc1 - dc0) == 0, string.format("DAPUIControls %d->%d", dc0, dc1))
  check("workspace_20cycles_total_autocmds_bounded", (ac1 - ac0) <= 4, string.format("non_lsp %d->%d (delta %+d)", ac0, ac1, ac1 - ac0))
  check("workspace_reset_state_clean", ws.current() == "default" and not vim.wo.wrap and vim.g.rice_scrollbar ~= false, "ws=" .. ws.current())

  -- 5. Adaptive picker presets across column widths
  local p_cfg = require("snacks").config.picker
  local pfn = p_cfg.layout.preset
  local orig_cols = vim.o.columns
  for _, tc in ipairs({ { 60, "select" }, { 84, "select" }, { 85, "vertical" }, { 114, "vertical" }, { 115, "default" }, { 160, "default" } }) do
    vim.o.columns = tc[1]
    check("picker_preset_" .. tc[1], pfn() == tc[2], "got=" .. tostring(pfn()))
  end
  vim.o.columns = orig_cols
  check("picker_no_forced_default_files_grep", p_cfg.sources.files.layout == nil and p_cfg.sources.grep.layout == nil, "ok")

  -- 6. WhichKey 1-cell toggle glyph width
  check("whichkey_toggle_glyph_width_1", vim.fn.strdisplaywidth("●") == 1 and vim.fn.strdisplaywidth("○") == 1, "w=1")

  -- 7. DAP adapter readiness & keymap consistency
  local dap = require("dap")
  pcall(require, "dap-go")
  local clldb = dap.adapters.codelldb
  check("dap_codelldb_ipv4_and_retries", type(clldb) == "table" and clldb.host == "127.0.0.1" and clldb.options and clldb.options.max_retries >= 28,
    "host=" .. tostring(clldb and clldb.host) .. " retries=" .. tostring(clldb and clldb.options and clldb.options.max_retries))
  check("dap_go_adapter_registered", type(dap.adapters.go) == "function", "type=" .. type(dap.adapters.go))
  local m_do = vim.fn.maparg(" do", "n", false, true)
  local m_dO = vim.fn.maparg(" dO", "n", false, true)
  check("dap_keymap_step_out_over_correct",
    m_do and m_do.desc == "Step Out" and m_dO and m_dO.desc == "Step Over",
    "do=" .. tostring(m_do and m_do.desc) .. " dO=" .. tostring(m_dO and m_dO.desc))

  -- 8. Intentional negative self-test mode (proves harness exits non-zero on failure)
  if vim.env.NVIM_REGRESSION_FORCE_FAIL == "1" then
    check("intentional_negative_fixture", false, "forced failure check")
  end
end, debug.traceback)

cleanup()
if not ok_run then
  fail = fail + 1
  lines[#lines + 1] = "ERROR " .. tostring(err_run)
end

lines[#lines + 1] = string.format("=== REGRESSION SUMMARY: PASS=%d FAIL=%d ===", pass, fail)
for _, l in ipairs(lines) do
  io.stdout:write(l .. "\n")
end
for _, c in ipairs(vim.lsp.get_clients()) do
  pcall(c.stop, c, true)
end
if fail > 0 then
  vim.cmd("cquit 1")
else
  vim.cmd("qa!")
end
