-- Dynamic Workspace System: Studio, Focus, Debug, Git, Documentation, Default.
-- Preserves unsaved buffers, working directories, terminals, and normal splits.
local M = {}
local performance = require("config.performance")

local function announce(name)
  local notify = #vim.api.nvim_list_uis() > 0 and Snacks.notifier.notify or vim.notify
  notify("Workspace: " .. name, vim.log.levels.INFO, { id = "horizon_workspace", timeout = 1250 })
end

local state = {
  current = "default",
  docs_prev = nil,
  focus_prev = nil,
}

local function is_edit_win(win)
  if not win or not vim.api.nvim_win_is_valid(win) then
    return false
  end
  local cfg = vim.api.nvim_win_get_config(win)
  if cfg.relative ~= "" then
    return false
  end
  local buf = vim.api.nvim_win_get_buf(win)
  if vim.bo[buf].buftype ~= "" then
    return false
  end
  local ft = vim.bo[buf].filetype
  if
    ft == "snacks_dashboard"
    or ft == "trouble"
    or ft == "DiffviewFiles"
    or ft:match("^snacks_")
    or ft:match("^dap")
  then
    return false
  end
  return true
end

local function focus_edit_win()
  if is_edit_win(vim.api.nvim_get_current_win()) then
    return true
  end
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if is_edit_win(win) then
      vim.api.nvim_set_current_win(win)
      return true
    end
  end
  return false
end

local function restore_focus_opts()
  if not state.focus_prev then
    return
  end
  local prev = state.focus_prev
  state.focus_prev = nil
  performance.focus = false
  performance.sync_scrollbar()
  if prev.rainbow and vim.g.rice_rainbow ~= false and vim.api.nvim_buf_is_loaded(prev.buf) then
    require("rainbow-delimiters").enable(prev.buf)
  end
  require("config.palette").apply_highlights()
end

function M.current()
  if state.current == "focus" and not (Snacks and Snacks.zen and Snacks.zen.win and Snacks.zen.win:valid()) then
    state.current = "default"
  end
  return state.current
end

local function restore_docs_opts()
  if not state.docs_prev then
    return
  end
  local prev = state.docs_prev
  state.docs_prev = nil
  if vim.api.nvim_win_is_valid(prev.win) and vim.api.nvim_win_get_buf(prev.win) == prev.buf then
    vim.wo[prev.win].wrap = prev.wrap
    vim.wo[prev.win].linebreak = prev.linebreak
    vim.wo[prev.win].conceallevel = prev.conceallevel
    vim.wo[prev.win].spell = prev.spell
  end
  if prev.buf and vim.api.nvim_buf_is_valid(prev.buf) then
    vim.b[prev.buf].snacks_indent = prev.snacks_indent
    if prev.restore_markdown and vim.api.nvim_buf_is_loaded(prev.buf) and vim.g.rice_markdown == prev.preference then
      vim.api.nvim_buf_call(prev.buf, require("render-markdown").buf_disable)
    end
  end
end

local function prune_dapui_controls()
  local ok, acs = pcall(vim.api.nvim_get_autocmds, { group = "DAPUIControls" })
  if not ok or not acs then
    return
  end
  for _, a in ipairs(acs) do
    if a.event == "WinClosed" or a.event == "BufWinLeave" then
      pcall(vim.api.nvim_del_autocmd, a.id)
    end
  end
end

local function close_aux_panels()
  restore_docs_opts()
  restore_focus_opts()
  if state.current == "debug" then
    require("config.palette").apply_highlights()
  end
  if Snacks and Snacks.picker then
    for _, picker in ipairs(Snacks.picker.get()) do
      if picker.opts and picker.opts.source ~= "explorer" then
        pcall(function()
          picker:close()
        end)
      end
    end
  end
  -- Safely close known auxiliary panels without touching unsaved code buffers.
  if package.loaded["dapui"] then
    pcall(require("dapui").close)
    prune_dapui_controls()
  end
  if vim.fn.exists(":DiffviewClose") == 2 then
    pcall(vim.cmd, "silent! DiffviewClose")
  end
  if package.loaded["trouble"] then
    pcall(function()
      local t = require("trouble")
      if t.is_open() then
        t.close()
      end
    end)
  end
  if Snacks and Snacks.zen and Snacks.zen.win and Snacks.zen.win:valid() then
    pcall(function()
      Snacks.zen.win:close()
    end)
  end
  if Snacks and Snacks.dim then
    pcall(Snacks.dim.disable)
  end
end

local function close_explorer()
  if not (Snacks and Snacks.picker) then
    return
  end
  for _, picker in ipairs(Snacks.picker.get({ source = "explorer" })) do
    pcall(function()
      picker:close()
    end)
  end
end

function M.studio()
  close_aux_panels()
  state.current = "studio"
  local root = LazyVim.root()
  local explorer = Snacks.picker.get({ source = "explorer" })[1]
  if not explorer then
    Snacks.explorer.open({ cwd = root })
  elseif explorer:cwd() ~= root then
    explorer:set_cwd(root)
    explorer:find()
  end
  announce("Studio")
end

function M.focus()
  if state.current == "focus" and Snacks and Snacks.zen and Snacks.zen.win and Snacks.zen.win:valid() then
    return
  end
  close_aux_panels()
  close_explorer()
  if not focus_edit_win() then
    state.current = "default"
    vim.notify("Focus Workspace requires an active code buffer", vim.log.levels.WARN)
    return
  end
  state.current = "focus"
  local buf = vim.api.nvim_get_current_buf()
  local rd = package.loaded["rainbow-delimiters"]
  state.focus_prev = { buf = buf, rainbow = rd and rd.is_enabled(buf) }
  performance.focus = true
  performance.sync_scrollbar()
  if state.focus_prev.rainbow then
    rd.disable(buf)
  end
  if Snacks and Snacks.zen then
    Snacks.zen({
      on_close = function()
        if state.current == "focus" then
          state.current = "default"
          restore_focus_opts()
        end
      end,
    })
  elseif Snacks and Snacks.dim then
    Snacks.dim.enable()
  end
  announce("Focus")
end

function M.debug()
  close_aux_panels()
  close_explorer()
  state.current = "debug"
  local ok, dapui = pcall(require, "dapui")
  if ok then
    dapui.open()
    local palette = require("config.palette")
    if palette.is_monokai() then
      vim.api.nvim_set_hl(0, "NormalNC", { fg = palette.colors.fg_muted, bg = palette.colors.panel })
    end
    announce("Debug")
  else
    state.current = "default"
    vim.notify("DAP UI unavailable", vim.log.levels.WARN)
  end
end

function M.git()
  close_aux_panels()
  close_explorer()
  state.current = "git"
  local ok = pcall(vim.cmd, "DiffviewOpen")
  if ok then
    announce("Git Review")
  else
    if Snacks and Snacks.picker then
      Snacks.picker.git_status()
    end
  end
end

function M.docs()
  close_aux_panels()
  close_explorer()
  if not focus_edit_win() then
    state.current = "default"
    vim.notify("Docs Workspace requires an active buffer", vim.log.levels.WARN)
    return
  end
  state.current = "docs"
  local win = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_get_current_buf()
  state.docs_prev = {
    win = win,
    buf = buf,
    wrap = vim.wo[win].wrap,
    linebreak = vim.wo[win].linebreak,
    conceallevel = vim.wo[win].conceallevel,
    spell = vim.wo[win].spell,
    snacks_indent = vim.b[buf].snacks_indent,
  }
  local rm = package.loaded["render-markdown"]
  if rm and not rm.get(buf) then
    state.docs_prev.restore_markdown = true
    state.docs_prev.preference = vim.g.rice_markdown
    rm.buf_enable()
  end
  vim.b[buf].snacks_indent = false
  vim.wo[win].wrap = true
  vim.wo[win].linebreak = true
  vim.wo[win].conceallevel = 2
  vim.wo[win].spell = false
  if Snacks and Snacks.dim then
    pcall(Snacks.dim.enable)
  end
  announce("Documentation")
end

function M.reset()
  close_aux_panels()
  close_explorer()
  state.current = "default"
  announce("Default")
end

function M.pick()
  local items = {
    { id = "studio", label = "Studio — Explorer + Code + Breadcrumbs" },
    { id = "focus", label = "Focus — Distraction-free Zen + Scope Dim" },
    { id = "debug", label = "Debug — DAP UI (Variables, Watches, Stack, Console)" },
    { id = "git", label = "Git — Diffview + Changed Files + Hunks" },
    { id = "docs", label = "Documentation — Markdown Render + Soft Wrap + Dim" },
    { id = "default", label = "Default — Close auxiliary workspace panels" },
  }
  vim.ui.select(items, {
    prompt = "Select Workspace Mode:",
    format_item = function(item)
      local marker = item.id == state.current and "● " or "  "
      return marker .. item.label
    end,
  }, function(choice)
    if not choice then
      return
    end
    if choice.id == "default" then
      M.reset()
    elseif M[choice.id] then
      M[choice.id]()
    end
  end)
end

function M.setup()
  local group = vim.api.nvim_create_augroup("horizon_workspace_lifecycle", { clear = true })
  vim.api.nvim_create_autocmd("InsertEnter", {
    group = group,
    callback = function()
      local notifier = package.loaded["snacks.notifier"]
      if notifier then
        notifier.hide("horizon_workspace")
      end
    end,
  })
  vim.api.nvim_create_autocmd("BufWinLeave", {
    group = group,
    callback = function(ev)
      if vim.bo[ev.buf].filetype == "dap-repl" then
        vim.schedule(prune_dapui_controls)
      end
    end,
  })
  vim.keymap.set("n", "<leader>uWp", M.pick, { desc = "Pick Workspace Mode" })
  vim.keymap.set("n", "<leader>uWs", M.studio, { desc = "Workspace: Studio" })
  vim.keymap.set("n", "<leader>uWf", M.focus, { desc = "Workspace: Focus" })
  vim.keymap.set("n", "<leader>uWd", M.debug, { desc = "Workspace: Debug" })
  vim.keymap.set("n", "<leader>uWg", M.git, { desc = "Workspace: Git" })
  vim.keymap.set("n", "<leader>uWm", M.docs, { desc = "Workspace: Docs" })
  vim.keymap.set("n", "<leader>uWr", M.reset, { desc = "Workspace: Reset" })
end

return M
