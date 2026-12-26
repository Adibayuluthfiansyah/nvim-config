local CLASSIC_ROWS = {
  "██╗      █████╗ ███████╗██╗   ██╗██╗   ██╗██╗███╗   ███╗          Z",
  "██║     ██╔══██╗╚══███╔╝╚██╗ ██╔╝██║   ██║██║████╗ ████║      Z    ",
  "██║     ███████║  ███╔╝  ╚████╔╝ ██║   ██║██║██╔████╔██║   z       ",
  "██║     ██╔══██║ ███╔╝    ╚██╔╝  ╚██╗ ██╔╝██║██║╚██╔╝██║ z         ",
  "███████╗██║  ██║███████╗   ██║    ╚████╔╝ ██║██║ ╚═╝ ██║           ",
  "╚══════╝╚═╝  ╚═╝╚══════╝   ╚═╝     ╚═══╝  ╚═╝╚═╝     ╚═╝           ",
}
local M = {}
local api = vim.api
local ns = api.nvim_create_namespace("orbit.focus")
local function span(text, hl)
  return { text, hl = "Orbit" .. hl }
end
local function space(n)
  return (" "):rep(math.max(n, 0))
end
local function fit(s, width)
  if width < 1 then
    return ""
  end
  if vim.fn.strdisplaywidth(s) <= width then
    return s
  end
  local i = 0
  while vim.fn.strdisplaywidth(vim.fn.strcharpart(s, 0, i + 1)) < width do
    i = i + 1
  end
  return vim.fn.strcharpart(s, 0, i) .. "…"
end

local function fit_path(path, width)
  if vim.fn.strdisplaywidth(path) <= width then
    return path
  end
  local parts = vim.split(path, "/", { plain = true, trimempty = true })
  local tail = table.remove(parts) or ""
  for i = #parts, 1, -1 do
    local longer = parts[i] .. "/" .. tail
    if vim.fn.strdisplaywidth(longer) + 2 > width then
      break
    end
    tail = longer
  end
  return "…/" .. fit(tail, width - 2)
end

local function light(d)
  local c = require("config.palette").colors
  local mix = require("config.surfaces").mix
  local pro = require("config.palette").is_monokai()
  local ramp = require("config.orbit.ramp" .. (pro and "Pro" or vim.o.background == "light" and "Light" or "Dark"))
  local mode = require("config.rice").motion_level()
  local count = mode == "full" and 6 or mode == "subtle" and 3 or 0
  if d.lit or vim.g.snacks_animate == false then
    count = 0
  end
  d.lit = true
  d.generation = (d.generation or 0) + 1
  local generation = d.generation
  local function draw(i)
    if generation ~= d.generation or not api.nvim_buf_is_valid(d.buf) then
      return
    end
    if api.nvim_get_current_buf() ~= d.buf or vim.g.snacks_animate == false then
      i = count
    end
    local intensity = i == count and 1 or 1 - (mode == "full" and 0.36 or 0.16) * (1 - i / count) ^ 3
    for n = 0, 47 do
      local fg, bg = unpack(ramp[n])
      if not pro then
        bg = mix(c.bg, bg, 0.18)
      end
      api.nvim_set_hl(
        0,
        "Orbit" .. n,
        { fg = i == count and fg or mix(c.bg, fg, intensity), bg = bg, bold = n % 24 >= 16 }
      )
    end
    if i < count then
      vim.defer_fn(function()
        draw(i + 1)
      end, 22)
    end
  end
  draw(0)
  api.nvim_set_hl(0, "Orbit48", { fg = c.fg, bg = c.bg, bold = true })
end

-- Snacks handles vertical navigation and all single-key actions.
local function bind(d)
  local selected, row = 1, 0
  local function focus(step)
    if not d.win or not api.nvim_win_is_valid(d.win) or api.nvim_win_get_buf(d.win) ~= d.buf then
      return
    end
    local r = api.nvim_win_get_cursor(d.win)[1]
    if r ~= row then
      selected, row = 1, r
    end
    api.nvim_buf_clear_namespace(d.buf, ns, 0, -1)
    for _, item in ipairs(d.items) do
      if item.choices and item._ and item._.row == r then
        selected = (selected - 1 + step) % #item.choices + 1
        local cur = item.choices[selected]
        local x = vim.fn.byteidx(d.lines[r], math.floor(d.col) + cur.col)
        if x < 0 then
          return
        end
        api.nvim_win_set_cursor(d.win, { r, x })
        api.nvim_buf_set_extmark(d.buf, ns, r - 1, x, {
          virt_text_pos = "overlay",
          priority = 300,
          virt_text = { { cur.key, "OrbitSelectedKey" }, { cur.text, "OrbitChoice" } },
        })
        return cur.action
      end
    end
  end
  local opts = { buffer = d.buf, nowait = true }
  vim.keymap.set("n", "<Tab>", function()
    focus(1)
  end, opts)
  vim.keymap.set("n", "<S-Tab>", function()
    focus(-1)
  end, opts)
  vim.keymap.set("n", "<CR>", function()
    local act = focus(0)
    if act then
      d:action(act)
    end
  end, opts)
  if d.focus_event then
    api.nvim_del_autocmd(d.focus_event)
  end
  d.focus_event = api.nvim_create_autocmd("CursorMoved", {
    buffer = d.buf,
    group = d.augroup,
    callback = function()
      focus(0)
    end,
  })
  focus(0)
end

-- A dashboard is visible before the user has chosen a file. Leave oldfiles intact.
local private_words = {
  credentials = true,
  secret = true,
  secrets = true,
  token = true,
  password = true,
  passwords = true,
  tokens = true,
}
local private_names = {
  [".ssh"] = true,
  [".aws"] = true,
  [".gnupg"] = true,
  [".netrc"] = true,
  [".npmrc"] = true,
  [".git-credentials"] = true,
  [".kube"] = true,
  id_rsa = true,
  id_ed25519 = true,
  id_ecdsa = true,
}

local function public_path(path)
  for part in path:lower():gmatch("[^/\\]+") do
    if private_names[part] or part == ".env" or part:match("^%.env%.") or part:match("^loot%f[%A]") then
      return false
    end
    if part:match("%.pem$") or part:match("%.key$") or part:match("%.p12$") or part:match("%.pfx$") then
      return false
    end
    for word in part:gmatch("%a+") do
      if private_words[word] then
        return false
      end
    end
    if part:match("private[_%-]?key") or part:match("access[_%-]?key") or part:match("api[_%-]?key") then
      return false
    end
  end
  return true
end

function M.render(d)
  local w, h = d._size.width, d._size.height
  local width = w >= 92 and 86 or w >= 60 and 56 or math.min(w, 44)
  -- Keep the largest plate that fits above the actions after a split.
  if vim.g.dashboard_art ~= "classic" and h >= 25 then
    if h < 27 then
      width = math.min(width, 44)
    elseif h < 31 then
      width = math.min(width, 56)
    end
  end
  d.opts.width = width
  local rice = require("config.rice")
  local palette = require("config.palette")
  require("config.surfaces").apply(palette)
  if not d.orbit then
    d.orbit = true
    local function update()
      vim.schedule(function()
        if d.win and api.nvim_win_is_valid(d.win) and api.nvim_win_get_buf(d.win) == d.buf then
          d:update()
        end
      end)
    end
    api.nvim_create_autocmd("User", { pattern = "HorizonMotion", group = d.augroup, callback = update })
    api.nvim_create_autocmd("ColorScheme", { group = d.augroup, callback = update })
  end
  vim.schedule(function()
    if api.nvim_buf_is_valid(d.buf) and d.win and api.nvim_win_is_valid(d.win) then
      bind(d)
    end
  end)
  local rows = {}
  local function row(t)
    rows[#rows + 1] = { text = t }
    return rows[#rows]
  end
  local function gap()
    row({ span(" ", "Soft") })
  end
  local compact = h < 18 or width < 44
  if not compact and vim.g.dashboard_art == "classic" and width >= 70 then
    for _, line in ipairs(CLASSIC_ROWS) do
      row({ span(space(math.floor((width - vim.fn.strdisplaywidth(line)) / 2)) .. line, "Title") })
    end
  elseif not compact and h >= (width == 86 and 31 or width == 56 and 27 or 25) then
    light(d)
    rows = vim.deepcopy(require("config.orbit.plate" .. width))
    for _, r in ipairs(rows) do
      if r.text then
        for _, chunk in ipairs(r.text) do
          if type(chunk[1]) == "string" then
            chunk[1] = chunk[1]:gsub("%-", "−")
          end
        end
      end
    end
  end
  local mark = "N  E  O  V  I  M"
  local ray = width == 86 and 11 or 6
  local dash = ("-"):rep(ray)
  if not compact then
    row({
      span(space((width - #mark) / 2 - ray - 3) .. dash .. "   ", "Rule"),
      span(mark, "Title"),
      span("   " .. dash, "Rule"),
    })
    gap()
  end
  local pad = width == 86 and 5 or 0
  local inner = width - 2 * pad
  local col = math.floor((inner + 2) / 3)
  local actions, labels, glyph = {}, {}, {}
  for _, item in ipairs(d.opts.preset.keys) do
    if item.section == "session" then
      item = Snacks.dashboard.sections.session(item)
      if item then
        item.action = function() require("config.sessions").load() end
      end
    end
    if item then
      actions[item.key] = item.action
      labels[item.key] = item.desc
      if item.key ~= "s" then
        glyph[item.key] = vim.trim(item.icon or "")
      end
    end
  end
  local function choices(keys, names)
    local t = {}
    local item = row(t)
    local pos = 0
    for j = 1, #keys do
      local k = keys:sub(j, j)
      local x = pad + (j - 1) * col
      if k ~= " " and (names or actions[k]) then
        t[#t + 1] = span(space(x - pos), "Text")
        if names then
          t[#t + 1] = span(names[j], "Title")
          pos = x + #names[j]
        else
          local sym = width >= 86 and glyph[k] and " " .. glyph[k] .. "  "
            or (width >= 56 and glyph[k] and " " .. glyph[k] .. " " or " ")
          local gutter = #keys == 1 and 2 or (width >= 86 and 4 or 2)
          local text = sym
            .. fit(labels[k], math.max(2, (#keys == 1 and inner or col) - vim.fn.strdisplaywidth(sym) - gutter))
          t[#t + 1] = span(k, "Key")
          t[#t + 1] = span(sym, "Icon")
          t[#t + 1] = span(text:sub(#sym + 1), "Text")
          pos = x + 1 + vim.fn.strdisplaywidth(text)
          item.choices = item.choices or {}
          table.insert(item.choices, { key = k, text = text, col = x, action = actions[k] })
          if item.key then
            table.insert(rows, { hidden = true, key = k, action = actions[k] })
          else
            item.key = k
            item.action = actions[k]
          end
        end
      end
    end
    return item
  end
  local function recent(k, label, path)
    if not actions[k] then
      return
    end
    -- Keep the extension and nearest directory when the panel narrows.
    local budget = width >= 44 and col - 3 or math.max(3, inner - 3)
    local ext = label:match("(%.[%w_]+)$")
    if ext and #ext + 3 <= budget and vim.fn.strdisplaywidth(label) > budget then
      label = fit(label, budget - #ext) .. ext
    end
    labels[k] = fit(label, budget)
    local it = choices(k)
    if width >= 44 then
      local x = col - 2 - vim.fn.strdisplaywidth(labels[k])
      table.insert(it.text, span(space(x) .. fit_path(path, inner - col), "Soft"))
    end
  end
  local cwd = vim.fn.getcwd()
  local private = vim.env.NVIM_ORBIT_PRIVATE == "1"
  local path = not private and public_path(cwd) and vim.fn.fnamemodify(cwd, ":~") or ""
  recent("s", width < 56 and "Resume" or "Resume session", path)
  local files = private and {} or Snacks.dashboard.sections.recent_files({ limit = 3, filter = public_path })()
  for i, it in ipairs(files) do
    actions[tostring(i)] = it.action
    recent(tostring(i), vim.fn.fnamemodify(it.file, ":t"), vim.fn.fnamemodify(it.file, ":~:h"))
  end
  if width >= 44 then
    gap()
    choices("123", { "Open", "Workspace", "Tools" })
    for _, line in ipairs({ "fpc", "gwl", "rmx", "n q" }) do
      choices(line)
    end
  else
    for key in ("fgrnpwmclxq"):gmatch(".") do
      choices(key)
    end
  end
  if not compact then
    gap()
    local startup = require("lazy").stats().startuptime
    local level = rice.motion_level():gsub("^%l", string.upper)
    local profile = rice.profile() == "full" and "Full Rice" or "Lightweight"
    local info = profile .. (width == 44 and " / " or "   /   ") .. level .. " motion"
    local name = palette.is_monokai() and "Monokai Pro" or vim.g.colors_name or "Neovim"
    local ms = width == 86 and startup and startup > 0 and ("   %.1f ms"):format(startup) or ""
    name = fit(name, inner - #info - #ms - 1)
    row({ span(space(pad) .. name .. ms .. space(inner - vim.fn.strdisplaywidth(name) - #ms - #info) .. info, "Soft") })
  end
  return rows
end
return M
