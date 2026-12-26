-- Rice Control Center: FULL RICE (default) & LIGHTWEIGHT profiles + granular toggles.
local M = {}

local state = {
  profile = vim.env.NVIM_RICE_PROFILE == "lightweight" and "lightweight" or "full",
  motion = (vim.env.NVIM_REDUCED_MOTION == "1" or vim.env.NVIM_RICE_PROFILE == "lightweight") and "reduced" or "full",
  mode_highlights = true,
  glimmer = true,
}

function M.profile()
  return state.profile
end

function M.motion_level()
  return state.motion
end

function M.mode_highlights_enabled()
  return state.mode_highlights
end

function M.native_trail()
  return vim.g.neovide ~= nil or vim.env.KITTY_WINDOW_ID ~= nil or vim.env.TERM == "xterm-kitty"
end

function M.set_motion_level(level)
  if level ~= "full" and level ~= "subtle" and level ~= "reduced" then
    return
  end
  state.motion = level
  local is_full = (level == "full")
  local is_active = (level ~= "reduced")

  vim.g.rice_glimmer = is_active and state.glimmer
  vim.g.snacks_scroll = is_active
  vim.g.snacks_animate = is_active
  vim.g.snacks_animate_indent = is_full and vim.g.neovide == nil
  vim.g.minianimate_disable = not is_full
  vim.api.nvim_exec_autocmds("User", { pattern = "HorizonMotion", modeline = false })
  if package.loaded["smear_cursor"] then
    require("smear_cursor").enabled = is_full and not M.native_trail()
  end
  if package.loaded["tiny-glimmer"] then
    local ok, tg = pcall(require, "tiny-glimmer")
    if ok then
      pcall(vim.g.rice_glimmer and tg.enable or tg.disable)
    end
  end
  if package.loaded["treewalker"] then
    local ok, tw = pcall(require, "treewalker")
    if ok and tw.opts then
      tw.opts.highlight = is_active
    end
  end
end

function M.cycle_motion_level()
  local next_level = state.motion == "full" and "subtle" or (state.motion == "subtle" and "reduced" or "full")
  M.set_motion_level(next_level)
  vim.notify("Motion · " .. next_level:gsub("^%l", string.upper), vim.log.levels.INFO)
end

local function set_motion(enabled)
  M.set_motion_level(enabled and "full" or "reduced")
end

local function set_breadcrumbs(enabled)
  vim.g.rice_breadcrumbs = enabled
  if not package.loaded.dropbar then
    return
  end
  local bar = require("dropbar.utils.bar")
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if enabled then
      bar.attach(vim.api.nvim_win_get_buf(win), win)
    elseif vim.wo[win].winbar == "%{%v:lua.dropbar()%}" then
      vim.wo[win][0].winbar = ""
    end
  end
end

local function set_scrollbar(enabled)
  vim.g.rice_scrollbar = enabled
  require("config.performance").sync_scrollbar()
end

local function set_rainbow(enabled)
  vim.g.rice_rainbow = enabled
  if not enabled and not package.loaded["rainbow-delimiters"] then
    return
  end
  local ok, rd = pcall(require, "rainbow-delimiters")
  if ok then
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_loaded(buf) then
        pcall(enabled and rd.enable or rd.disable, buf)
      end
    end
  end
end

local function set_context(enabled)
  vim.g.rice_context = enabled
  if not enabled and not package.loaded["treesitter-context"] then
    return
  end
  local ok, tc = pcall(require, "treesitter-context")
  if ok then
    if enabled then
      pcall(tc.enable)
    else
      pcall(tc.disable)
    end
  end
end

local function set_colors(enabled)
  vim.g.rice_colors = enabled
  if not enabled and not package.loaded["nvim-highlight-colors"] then
    return
  end
  local ok, hc = pcall(require, "nvim-highlight-colors")
  if ok then
    if enabled then
      pcall(hc.turnOn)
    else
      pcall(hc.turnOff)
    end
  end
end

local function set_inline_diag(enabled)
  local ok, tid = pcall(require, "tiny-inline-diagnostic")
  if ok then
    if enabled then
      vim.diagnostic.config({ virtual_text = false })
      pcall(tid.enable)
    else
      pcall(tid.disable)
      vim.diagnostic.config({ virtual_text = true })
    end
  end
end

function M.apply_profile(name)
  if name ~= "full" and name ~= "lightweight" then
    return
  end
  state.profile = name
  local full = (name == "full")
  local reduced = vim.env.NVIM_REDUCED_MOTION == "1"

  set_motion(full and not reduced)
  set_breadcrumbs(full)
  set_scrollbar(full)
  set_rainbow(full)
  set_context(full)
  set_colors(full)
  if package.loaded.gitsigns then
    require("gitsigns").toggle_current_line_blame(full)
  end
  state.mode_highlights = full
  vim.g.snacks_indent = true
  if not full then
    require("config.palette").apply_highlights()
  end

  vim.notify(full and "Full Rice" or "Lightweight", vim.log.levels.INFO)
end

function M.toggle_profile()
  M.apply_profile(state.profile == "full" and "lightweight" or "full")
end

function M.setup()
  if state.profile == "lightweight" then
    state.mode_highlights = false
    vim.g.rice_scrollbar = false
  end

  if not (Snacks and Snacks.toggle) then
    return
  end

  local toggle_icon = { enabled = "●", disabled = "○" }

  -- Preserve <leader>ua as master motion toggle (now also controls tiny-glimmer).
  Snacks.toggle({
    name = "Editor animations",
    icon = toggle_icon,
    get = function()
      return vim.g.snacks_animate ~= false
    end,
    set = set_motion,
  }):map("<leader>ua")

  Snacks.toggle({
    name = "Full profile",
    notify = false,
    icon = toggle_icon,
    get = function()
      return state.profile == "full"
    end,
    set = function(enabled)
      M.apply_profile(enabled and "full" or "lightweight")
    end,
  }):map("<leader>urp")

  Snacks.toggle({
    name = "Edit feedback",
    icon = toggle_icon,
    notify = false,
    get = function()
      return vim.g.rice_glimmer ~= false and state.motion ~= "reduced"
    end,
    set = function(enabled)
      if state.motion == "reduced" then
        vim.notify("Edit feedback stays static in Reduced Motion")
        return
      end
      state.glimmer = enabled
      vim.g.rice_glimmer = enabled
      vim.notify(enabled and "Edit feedback · Animated" or "Edit feedback · Static")
      local ok, tg = pcall(require, "tiny-glimmer")
      if ok then
        pcall(enabled and tg.enable or tg.disable)
      end
    end,
  }):map("<leader>urg")

  Snacks.toggle({
    name = "Breadcrumbs",
    icon = toggle_icon,
    get = function()
      return vim.g.rice_breadcrumbs ~= false
    end,
    set = set_breadcrumbs,
  }):map("<leader>urb")

  Snacks.toggle({
    name = "Indent guides",
    icon = toggle_icon,
    get = function()
      return vim.g.snacks_indent ~= false
    end,
    set = function(enabled)
      vim.g.snacks_indent = enabled
      if Snacks.indent then
        pcall(enabled and Snacks.indent.enable or Snacks.indent.disable)
      end
    end,
  }):map("<leader>urs")

  Snacks.toggle({
    name = "Rainbow Delimiters",
    icon = toggle_icon,
    get = function()
      return vim.g.rice_rainbow ~= false
    end,
    set = function(enabled)
      vim.g.rice_rainbow = enabled
      set_rainbow(enabled)
    end,
  }):map("<leader>urr")

  Snacks.toggle({
    name = "Sticky Code Context",
    icon = toggle_icon,
    get = function()
      local ok, tc = pcall(require, "treesitter-context")
      return ok and tc.enabled()
    end,
    set = set_context,
  }):map("<leader>urc")

  Snacks.toggle({
    name = "Scrollbar",
    icon = toggle_icon,
    get = function()
      return vim.g.rice_scrollbar ~= false
    end,
    set = set_scrollbar,
    notify = function(enabled)
      local view = package.loaded["satellite.view"]
      local status = not enabled and "Off" or (view and view.enabled() and "On" or "Paused")
      Snacks.notify.info("Scrollbar · " .. status, { id = "rice_scrollbar" })
    end,
  }):map("<leader>urv")

  Snacks.toggle({
    name = "Markdown Rendering",
    icon = toggle_icon,
    get = function()
      return vim.g.rice_markdown ~= false
    end,
    set = function(enabled)
      vim.g.rice_markdown = enabled
      local ok, rm = pcall(require, "render-markdown")
      if ok then
        pcall(enabled and rm.enable or rm.disable)
      end
    end,
  }):map("<leader>urm")

  Snacks.toggle({
    name = "Color swatches",
    icon = toggle_icon,
    get = function()
      return vim.g.rice_colors ~= false
    end,
    set = set_colors,
  }):map("<leader>urk")

  Snacks.toggle({
    name = "Inline diagnostics",
    icon = toggle_icon,
    get = function()
      return vim.g.rice_inline_diag ~= false
    end,
    set = function(enabled)
      vim.g.rice_inline_diag = enabled
      set_inline_diag(enabled)
    end,
  }):map("<leader>urd")

  Snacks.toggle({
    name = "Dynamic Mode Highlights",
    icon = toggle_icon,
    get = function()
      return state.mode_highlights
    end,
    set = function(enabled)
      state.mode_highlights = enabled
      if not enabled then
        require("config.palette").apply_highlights()
      end
    end,
  }):map("<leader>urh")

  vim.keymap.set("n", "<leader>urM", M.cycle_motion_level, { desc = "Cycle Motion (Full / Subtle / Reduced)" })
end

return M
