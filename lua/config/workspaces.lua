-- Dynamic Workspace System: Studio, Focus, Debug, Git, Documentation, Default.
-- Preserves unsaved buffers, working directories, terminals, and normal splits.
local M = {}

local state = {
  current = "default",
  docs_prev = nil,
}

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
  if prev.win and vim.api.nvim_win_is_valid(prev.win) then
    vim.wo[prev.win].wrap = prev.wrap
    vim.wo[prev.win].linebreak = prev.linebreak
    vim.wo[prev.win].conceallevel = prev.conceallevel
    vim.wo[prev.win].spell = prev.spell
  end
end

local function close_aux_panels()
  restore_docs_opts()
  -- Safely close known auxiliary panels without touching unsaved code buffers.
  if package.loaded["dapui"] then
    pcall(require("dapui").close)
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
  if Snacks and Snacks.explorer then
    local existing = Snacks.picker.get({ source = "explorer" })
    if #existing == 0 then
      Snacks.explorer.open()
    end
  end
  vim.g.rice_breadcrumbs = true
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_is_valid(win) then
      pcall(vim.api.nvim_win_call, win, function()
        vim.cmd("doautocmd BufWinEnter")
      end)
    end
  end
  vim.notify("Workspace: Studio", vim.log.levels.INFO)
end

function M.focus()
  close_aux_panels()
  close_explorer()
  state.current = "focus"
  if Snacks and Snacks.zen then
    Snacks.zen()
  elseif Snacks and Snacks.dim then
    Snacks.dim.enable()
  end
  vim.notify("Workspace: Focus", vim.log.levels.INFO)
end

function M.debug()
  close_aux_panels()
  close_explorer()
  state.current = "debug"
  local ok, dapui = pcall(require, "dapui")
  if ok then
    dapui.open()
    vim.notify("Workspace: Debug", vim.log.levels.INFO)
  else
    vim.notify("DAP UI unavailable", vim.log.levels.WARN)
  end
end

function M.git()
  close_aux_panels()
  close_explorer()
  state.current = "git"
  local ok = pcall(vim.cmd, "DiffviewOpen")
  if ok then
    vim.notify("Workspace: Git Review", vim.log.levels.INFO)
  else
    if Snacks and Snacks.picker then
      Snacks.picker.git_status()
    end
  end
end

function M.docs()
  close_aux_panels()
  close_explorer()
  state.current = "docs"
  local win = vim.api.nvim_get_current_win()
  state.docs_prev = {
    win = win,
    wrap = vim.wo[win].wrap,
    linebreak = vim.wo[win].linebreak,
    conceallevel = vim.wo[win].conceallevel,
    spell = vim.wo[win].spell,
  }
  local ok, rm = pcall(require, "render-markdown")
  if ok then
    pcall(rm.enable)
  end
  vim.wo[win].wrap = true
  vim.wo[win].linebreak = true
  vim.wo[win].conceallevel = 2
  vim.wo[win].spell = false
  if Snacks and Snacks.dim then
    pcall(Snacks.dim.enable)
  end
  vim.notify("Workspace: Documentation", vim.log.levels.INFO)
end

function M.reset()
  close_aux_panels()
  close_explorer()
  state.current = "default"
  vim.notify("Workspace: Default", vim.log.levels.INFO)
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
  vim.keymap.set("n", "<leader>uWp", M.pick, { desc = "Pick Workspace Mode" })
  vim.keymap.set("n", "<leader>uWs", M.studio, { desc = "Workspace: Studio" })
  vim.keymap.set("n", "<leader>uWf", M.focus, { desc = "Workspace: Focus" })
  vim.keymap.set("n", "<leader>uWd", M.debug, { desc = "Workspace: Debug" })
  vim.keymap.set("n", "<leader>uWg", M.git, { desc = "Workspace: Git" })
  vim.keymap.set("n", "<leader>uWm", M.docs, { desc = "Workspace: Docs" })
  vim.keymap.set("n", "<leader>uWr", M.reset, { desc = "Workspace: Reset" })
end

return M
