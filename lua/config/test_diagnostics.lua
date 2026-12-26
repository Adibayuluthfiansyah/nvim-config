local api = vim.api
local ns = api.nvim_create_namespace("neotest")

local function line_at(buf, row)
  if row and row >= 0 and row < api.nvim_buf_line_count(buf) then
    return api.nvim_buf_get_lines(buf, row, row + 1, false)[1]
  end
end

local group = api.nvim_create_augroup("horizon_tests", { clear = true })
local function update(buf, adapter, results, snapshot)
  local items = vim.tbl_filter(function(d)
    local data = d.user_data
    return data and (data.adapter ~= adapter or results[data.id] == nil) and line_at(buf, d.lnum) == data.code
  end, vim.diagnostic.get(buf, { namespace = ns }))
  if snapshot then
    local unchanged = api.nvim_buf_get_changedtick(buf) == snapshot.tick
    for id, result in pairs(results) do
      for _, err in ipairs(result.errors or {}) do
        local row = err.line or snapshot.rows[id]
        local code = line_at(buf, row)
        if code and (unchanged or (snapshot.lines and snapshot.lines[row + 1] == code)) then
          items[#items + 1] = {
            lnum = row,
            col = (code:find("%S") or 1) - 1,
            message = err.message,
            source = "neotest",
            severity = err.severity or require("neotest.config").diagnostic.severity,
            user_data = { adapter = adapter, id = id, code = code },
          }
        end
      end
    end
  end
  vim.diagnostic.set(ns, buf, items)
  if adapter then
    api.nvim_clear_autocmds({ group = group, buffer = buf, event = { "TextChanged", "InsertLeave", "BufWritePost" } })
    if #items > 0 then
      api.nvim_create_autocmd({ "TextChanged", "InsertLeave", "BufWritePost" }, {
        group = group,
        buffer = buf,
        callback = function()
          update(buf, nil, {})
          return vim.tbl_isempty(vim.diagnostic.get(buf, { namespace = ns }))
        end,
      })
    end
  end
end

return function(client)
  local runs = {}
  local fallback = vim.diagnostic.config(nil, ns).virtual_text
  vim.diagnostic.config({
    virtual_text = function()
      if package.loaded["tiny-inline-diagnostic"] and vim.g.rice_inline_diag ~= false then
        return false
      end
      return fallback or vim.diagnostic.config().virtual_text
    end,
  }, ns)
  api.nvim_create_autocmd("BufUnload", {
    group = group,
    callback = function(ev)
      runs[ev.buf] = nil
      if not vim.tbl_isempty(vim.diagnostic.get(ev.buf, { namespace = ns })) then
        vim.diagnostic.reset(ns, ev.buf)
        api.nvim_clear_autocmds({ group = group, buffer = ev.buf })
      end
    end,
  })

  client.listeners.run = function(adapter, _, ids)
    if vim.in_fast_event() then
      require("nio").scheduler()
    end
    local files, snapshots = {}, {}
    for _, buf in ipairs(api.nvim_list_bufs()) do
      if api.nvim_buf_is_loaded(buf) and vim.bo[buf].buflisted then
        files[api.nvim_buf_get_name(buf)] = buf
      end
    end
    for _, id in ipairs(ids) do
      local node = client:get_position(id, { adapter = adapter })
      local pos = node and node:data()
      local buf = pos and files[pos.path]
      if buf and pos.type == "test" then
        if not snapshots[buf] then
          snapshots[buf] = {
            tick = api.nvim_buf_get_changedtick(buf),
            lines = not require("config.performance").huge(buf) and api.nvim_buf_get_lines(buf, 0, -1, false),
            rows = {},
          }
        end
        local range = node:closest_value_for("range")
        snapshots[buf].rows[id] = range and range[1] or false
      end
    end
    for buf, snapshot in pairs(snapshots) do
      runs[buf] = runs[buf] or {}
      runs[buf][adapter] = runs[buf][adapter] or {}
      for id in pairs(snapshot.rows) do
        runs[buf][adapter][id] = snapshot
      end
      update(buf, adapter, snapshot.rows)
    end
  end

  client.listeners.results = function(adapter, results, partial)
    if vim.in_fast_event() then
      require("nio").scheduler()
    end
    local current = client:get_results(adapter)
    for buf, adapters in pairs(runs) do
      local pending = adapters[adapter] or {}
      local batches = {}
      for id, snapshot in pairs(pending) do
        if results[id] and current[id] == results[id] then
          batches[snapshot] = batches[snapshot] or {}
          batches[snapshot][id] = results[id]
          if not partial then
            pending[id] = nil
          end
        end
      end
      for snapshot, batch in pairs(batches) do
        update(buf, adapter, batch, snapshot)
      end
      if not next(pending) then
        adapters[adapter] = nil
      end
      if not next(adapters) then
        runs[buf] = nil
      end
    end
  end
end
