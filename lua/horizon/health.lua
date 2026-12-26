local M = {}
local h = vim.health
local function list(items)
  return #items > 0 and table.concat(items, ", ") or "none"
end

function M.check()
  local buf = vim.fn.bufnr("#")
  if buf < 1 or not vim.api.nvim_buf_is_loaded(buf) then
    buf = vim.api.nvim_get_current_buf()
  end
  local info = require("config.project").detect(buf)
  h.start("Event Horizon")
  h.info("Buffer · " .. vim.api.nvim_buf_get_name(buf))
  h.info("Project root · " .. info.root .. " (" .. (info.marker or "editor") .. ")")
  h.info("Git root · " .. (info.git or "none"))
  h.info("Package manager · " .. (info.manager or "none"))
  if info.workspace then
    h.info("Cargo workspace · " .. info.workspace)
  end
  if info.error then
    h.warn(info.error)
  end
  h.info("Profile · " .. require("config.rice").profile() .. " · motion " .. require("config.rice").motion_level())
  local perf = require("config.performance")
  if perf.huge(buf) then
    h.warn("Huge · size or long lines pause completion and decorations")
  elseif perf.large_buffer(buf) then
    h.info("Large · 5000+ lines pause split animation and limit scrollbar")
  end
  if perf.skip_colors(buf) or vim.g.rice_colors == false then
    h.info("Swatches off · profile, filetype or line limit")
  end
  h.start("Language tools")
  local seen = {}
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
    local key = client.name .. " · " .. (client.root_dir or "single file")
    if seen[key] then
      h.warn("Duplicate LSP · " .. key)
    else
      h.info("LSP · " .. key)
    end
    seen[key] = true
  end
  if not next(seen) then
    h.info("LSP · none attached. Check :checkhealth vim.lsp and :LspLog")
  end
  local formats = {}
  for _, fmt in ipairs(LazyVim.format.resolve(buf)) do
    if fmt.active then
      vim.list_extend(formats, fmt.resolved)
    end
  end
  h.info("Formatter · " .. list(formats) .. " · :LazyFormatInfo")
  local ft = vim.bo[buf].ft
  local lint = require("lint")
  local linters = require("config.project").linters(buf)
  h.info("Linter · " .. list(linters))
  local tools = {}
  for _, name in ipairs(linters) do
    local linter = lint.linters[name]
    if type(linter) == "table" and type(linter.cmd) == "string" then
      tools[linter.cmd] = true
    end
  end
  for _, cmd in pairs(info.commands) do
    tools[cmd[1]] = true
  end
  local debugger = ({
    python = "debugpy-adapter",
    go = "dlv",
    c = "codelldb",
    cpp = "codelldb",
    rust = "codelldb",
    php = "php-debug-adapter",
    javascript = "js-debug-adapter",
    typescript = "js-debug-adapter",
  })[ft]
  if debugger then
    tools[debugger] = true
  end
  h.info("DAP executable · " .. (debugger or "no default"))
  local dap = package.loaded.dap
  h.info("DAP adapters · " .. (dap and list(vim.tbl_keys(dap.adapters)) or "on demand · SPC du"))
  local nt = package.loaded.neotest
  h.info("Test adapters · " .. (nt and list(nt.state.adapter_ids()) or "on demand · SPC tt"))
  for _, tool in ipairs(vim.fn.sort(vim.tbl_keys(tools))) do
    local path = vim.fn.exepath(tool)
    if path == "" then
      h.warn("Missing executable · " .. tool .. ". Check PATH, project dependencies or :Mason")
    else
      h.ok(tool .. " · " .. path)
    end
  end
end
return M
