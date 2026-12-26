local M = {}
local function warn(msg)
  vim.notify(msg, vim.log.levels.WARN, { title = "Sessions" })
  return false
end

local function valid(file)
  if not file or vim.fn.filereadable(file) == 0 then
    return false
  end
  local ok, tail = pcall(vim.fn.readfile, file, "", -5)
  return ok and vim.tbl_contains(tail, "unlet SessionLoad")
end

local function prepare()
  local file = require("persistence").current()
  if valid(file) then
    local ok, err = vim.uv.fs_copyfile(file, file .. ".bak")
    if not ok then
      warn(err)
    end
  end
  local name = require("config.workspaces").current()
  vim.g.HorizonWorkspace = (name == "studio" or name == "docs") and name or nil
end

function M.setup()
  local group = vim.api.nvim_create_augroup("horizon_sessions", { clear = true })
  vim.api.nvim_create_autocmd("User", { group = group, pattern = "PersistenceSavePre", callback = prepare })
  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "PersistenceSavePost",
    callback = function()
      vim.g.HorizonWorkspace = nil
    end,
  })
end

function M.save()
  local p = require("persistence")
  p.fire("SavePre")
  local ok, err = pcall(p.save)
  p.fire("SavePost")
  if not ok then
    return warn(err)
  end
  vim.notify("Session saved", nil, { id = "horizon_session" })
  return true
end

function M.load(file)
  local p = require("persistence")
  if not file then
    file = p.current()
    if vim.fn.filereadable(file) == 0 and not valid(file .. ".bak") then
      file = p.current({ branch = false })
    end
  end
  if not valid(file) then
    if not valid(file .. ".bak") then
      return warn("No complete session found. Use SPC qS to select another.")
    end
    file = file .. ".bak"
    warn("Restoring previous session from backup")
  end
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].modified and vim.bo[buf].buftype ~= "nofile" then
      return warn("Save modified buffers before restoring")
    end
  end
  local ws = require("config.workspaces")
  if ws.current() ~= "default" then
    ws.reset()
  end
  p.fire("LoadPre")
  vim.g.HorizonWorkspace = nil
  local ok, err = pcall(vim.cmd.source, vim.fn.fnameescape(file))
  local name = vim.g.HorizonWorkspace
  vim.g.HorizonWorkspace = nil
  if not ok then
    vim.g.SessionLoad = nil
    p.stop()
    return warn("Restore failed. Autosave stopped. " .. err)
  end
  p.fire("LoadPost")
  if name == "studio" or name == "docs" then
    ws[name]()
  end
  return true
end

function M.select()
  vim.ui.select(require("persistence").list(), {
    prompt = "Restore session",
    format_item = function(file)
      return vim.fs.basename(file):gsub("%.vim$", ""):gsub("%%", "/")
    end,
  }, function(file)
    if file then
      M.load(file)
    end
  end)
end

return M
