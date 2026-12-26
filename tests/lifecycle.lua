local api = vim.api
local count = tonumber(vim.env.NVIM_CYCLES) or 60
local log = assert(vim.env.LOG)
local base, win = api.nvim_get_current_buf(), api.nvim_get_current_win()
local function record(data)
  vim.fn.writefile({ vim.json.encode(data) }, log, "a")
end
local function later(ms, fn)
  vim.defer_fn(function()
    local ok, err = xpcall(fn, debug.traceback)
    if not ok then
      record({ failure = err })
      vim.cmd("cq!")
    end
  end, ms)
end

local function sample(step)
  local s = {
    step = step,
    buffers = #api.nvim_list_bufs(),
    ac = #api.nvim_get_autocmds({}),
    active = 0,
    rss = vim.uv.resident_set_memory() / 1048576,
    err = vim.v.errmsg,
    floats = {},
    normal = 0,
  }
  vim.uv.walk(function(h)
    if h:is_active() then
      s.active = s.active + 1
    end
  end)
  for _, w in ipairs(api.nvim_list_wins()) do
    local cfg = api.nvim_win_get_config(w)
    if cfg.relative == "" then
      s.normal = s.normal + 1
    else
      local ft = vim.bo[api.nvim_win_get_buf(w)].filetype
      if ft == "" and cfg.relative == "win" and cfg.win == win and vim.wo[w].winhighlight == "Normal:Normal" then
        ft = "satellite"
      end
      s.floats[ft] = (s.floats[ft] or 0) + 1
      if ft == "smear-cursor" then
        assert(cfg.hide, "cursor residue")
      end
    end
  end
  local history = Snacks.notifier.get_history({
    filter = function(item)
      return item.msg:match("^Workspace: ") ~= nil
    end,
  })
  s.history = #history
  record(s)
  assert(s.normal == 1 and api.nvim_get_current_win() == win and api.nvim_get_current_buf() == base)
  assert((s.floats["smear-cursor"] or 0) <= 12 and (s.floats.satellite or 0) <= 1)
  return s
end

local ws = require("config.workspaces")
local function cycle(i)
  if i % 10 == 0 then
    sample(i)
  end
  if i == count then
    later(4000, function()
      local state = sample("drain")
      for ft in pairs(state.floats) do
        assert(ft == "smear-cursor" or ft == "satellite", "leftover float: " .. ft)
      end
      assert(state.history == 1 and state.err == "", vim.inspect(state))
      assert(ws.current() == "default" and #Snacks.picker.get() == 0)
      api.nvim_input("iHorizon")
      later(500, function()
        assert(vim.fn.mode() == "i" and require("smear_cursor").cursor_color == "Cursor")
        api.nvim_input(vim.keycode("<C-c>"))
        later(500, function()
          assert(vim.fn.mode() == "n" and require("smear_cursor").cursor_color == "none")
          sample("restored")
          later(4000, function()
            local idle = sample("idle")
            assert(idle.err == "" and not idle.floats.snacks_notif and idle.history == 1, vim.inspect(idle))
            vim.cmd("qa!")
          end)
        end)
      end)
    end)
    return
  end
  vim.cmd("vsplit THIRD_PARTY_NOTICES.md")
  for _, key in ipairs({ "[[", "]]" }) do
    assert(vim.fn.maparg(key, "n") ~= "" and vim.fn.maparg(key, "x") ~= "")
  end
  local edit = api.nvim_get_current_win()
  ws.docs()
  ws.reset()
  assert(api.nvim_get_current_win() == edit and api.nvim_get_current_buf() ~= base)
  vim.cmd.close()
  later(90, function()
    cycle(i + 1)
  end)
end
later(1800, function()
  assert(vim.b.gitsigns_head)
  local p = Snacks.picker.grep({ cwd = vim.fn.getcwd(), search = "config.remote_clipboard" })
  assert(vim.wait(4000, function()
    return p.list.win:buf_valid()
      and table.concat(api.nvim_buf_get_lines(p.list.win.buf, 0, -1, false), " "):find("options.lua", 1, true)
  end, 5))
  p:close()
  later(600, function()
    cycle(0)
  end)
end)
