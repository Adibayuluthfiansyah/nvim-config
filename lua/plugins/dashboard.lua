-- Chiseled Steel 3D Heavy-Metal NEOVIM Dashboard.
-- Symmetrical Metallica-inspired bookend wordmark (extended outer N & M fangs,
-- razor diagonal cuts, ExtraBold inner E-O-V-I) with machined ╗║╝═╲╱ 3D bevel extrusion
-- and consistent top-left directional lighting (#d8f5ba specular rim, #a9dc76 face,
-- #789950 bevel, #4a6336 chiseled 3D side).
-- Recoverable fallback: auto-uses classic 6-row LazyVim artwork on narrow terminals (<80 cols)
-- or when `vim.g.dashboard_art = "classic"`.

local METAL_BASE = {
  "◢█◣                                                                ◢█◣",
  "◥██◣      ◢██                                          ██◣       ◢██◤ ",
  " ███◣     ███  ◢███████◣  ◢██████◣  ◢█◣     ◢█◣  ◢██◣  ███◣    ◢███   ",
  " ███◥█◣   ███  ███▀▀▀▀▀◤ ◢██◤  ◥██◣ ◥██◣   ◢██◤  ████  ███◥█◣◢█◤███   ",
  " ███ ◥██◣ ███  ██████◣   ███    ███  ◥██◣ ◢██◤   ████  ███ ◥██◤ ███   ",
  " ███  ◥██◣███  ███▀▀▀    ███    ███   ◥██◣██◤    ████  ███  ◥◤  ███   ",
  " ███   ◥█████  ███▄▄▄▄▄◣ ◥██◣  ◢██◤    ◥███◤     ████  ███      ███   ",
  " ███    ◥████  ◥███████◤  ◥██████◤      ◥█◤      ◥██◤  ███      ███   ",
  "◢██◤      ◥██                            ▼             ◥█◤      ◥██◣  ",
  "◥█◤                                                              ◥█◤  ",
}

-- Preserved original artwork from LazyVim v16.0.2 (0fa4a847929fc).
local CLASSIC_ROWS = {
  "██╗      █████╗ ███████╗██╗   ██╗██╗   ██╗██╗███╗   ███╗          Z",
  "██║     ██╔══██╗╚══███╔╝╚██╗ ██╔╝██║   ██║██║████╗ ████║      Z    ",
  "██║     ███████║  ███╔╝  ╚████╔╝ ██║   ██║██║██╔████╔██║   z       ",
  "██║     ██╔══██║ ███╔╝    ╚██╔╝  ╚██╗ ██╔╝██║██║╚██╔╝██║ z         ",
  "███████╗██║  ██║███████╗   ██║    ╚████╔╝ ██║██║ ╚═╝ ██║           ",
  "╚══════╝╚═╝  ╚═╝╚══════╝   ╚═╝     ╚═══╝  ╚═╝╚═╝     ╚═╝           ",
}

local SOLID = { ["█"] = true, ["◢"] = true, ["◣"] = true, ["◤"] = true, ["◥"] = true, ["▀"] = true, ["▄"] = true, ["▼"] = true }
local HL_MAP = {
  E = "SnacksMetalEdge",
  F = "SnacksMetalFace",
  B = "SnacksMetalBevel",
  S = "SnacksMetalSide",
}

local function utf8_chars(str)
  local t = {}
  local len = vim.fn.strchars(str)
  for i = 0, len - 1 do
    t[i + 1] = vim.fn.strcharpart(str, i, 1)
  end
  return t
end

-- Build 3D Chiseled Steel chunks directly from METAL_BASE with consistent top-left light source.
local function build_chiseled_chunks()
  local H = #METAL_BASE
  local grid = {}
  local W = 0
  for r = 1, H do
    grid[r] = utf8_chars(METAL_BASE[r])
    W = math.max(W, #grid[r])
  end
  for r = 1, H do
    for c = #grid[r] + 1, W do
      grid[r][c] = " "
    end
  end

  local OH, OW = H + 1, W + 1
  local ch, hl = {}, {}
  for r = 1, OH do
    ch[r], hl[r] = {}, {}
    for c = 1, OW do
      ch[r][c], hl[r][c] = " ", " "
    end
  end

  -- Pass 1: Clean machined 3D bottom-right bevel extrusion (zero stipple noise!)
  for r = 1, H do
    for c = 1, W do
      local g = grid[r][c]
      if SOLID[g] then
        local has_r = (c < W and SOLID[grid[r][c + 1]])
        local has_d = (r < H and SOLID[grid[r + 1][c]])
        local sym
        if g == "◣" or g == "◥" then
          sym = "╲"
        elseif g == "◢" or g == "◤" then
          sym = "╱"
        elseif not has_r and not has_d then
          sym = "╝"
        elseif not has_r then
          sym = "║"
        elseif not has_d then
          sym = "═"
        else
          sym = nil
        end
        if sym then
          ch[r + 1][c + 1] = sym
          hl[r + 1][c + 1] = "S"
        end
      end
    end
  end

  -- Pass 2: Front metallic face + top-left specular rim + lower-right chamfer bevel
  for r = 1, H do
    for c = 1, W do
      local g = grid[r][c]
      if SOLID[g] then
        ch[r][c] = g
        local up_empty = (r == 1 or not SOLID[grid[r - 1][c]])
        local left_empty = (c == 1 or not SOLID[grid[r][c - 1]])
        local down_empty = (r == H or not SOLID[grid[r + 1][c]])
        local right_empty = (c == W or not SOLID[grid[r][c + 1]])
        if (up_empty and (left_empty or g == "◢" or g == "▀" or g == "◥")) or (up_empty and r <= 3) then
          hl[r][c] = "E"
        elseif (down_empty and right_empty) or g == "▄" or g == "▼" then
          hl[r][c] = "B"
        else
          hl[r][c] = "F"
        end
      end
    end
  end

  -- Compress contiguous cells sharing the same highlight into Snacks text chunks
  local chunks = {}
  for r = 1, OH do
    local run_chars, run_hl = {}, hl[r][1]
    for c = 1, OW do
      if hl[r][c] ~= run_hl then
        chunks[#chunks + 1] = { table.concat(run_chars), hl = HL_MAP[run_hl] }
        run_chars = { ch[r][c] }
        run_hl = hl[r][c]
      else
        run_chars[#run_chars + 1] = ch[r][c]
      end
    end
    if #run_chars > 0 then
      chunks[#chunks + 1] = { table.concat(run_chars), hl = HL_MAP[run_hl] }
    end
    if r < OH then
      chunks[#chunks + 1] = { "\n" }
    end
  end
  return chunks
end

local function use_classic()
  return vim.g.dashboard_art == "classic" or vim.o.columns < 78
end

local function build_header_section()
  if use_classic() then
    local chunks = {}
    for i, row in ipairs(CLASSIC_ROWS) do
      chunks[#chunks + 1] = { row, hl = "SnacksMetalFace" }
      if i < #CLASSIC_ROWS then
        chunks[#chunks + 1] = { "\n" }
      end
    end
    return { align = "center", padding = 1, text = chunks }
  end
  return { align = "center", padding = 1, text = build_chiseled_chunks() }
end

local function build_divider()
  return {
    align = "center",
    padding = 1,
    text = {
      { "───────────────────────────────────────────────────────────────────────", hl = "SnacksDashboardRule" },
    },
  }
end

local active_timer = nil

local function stop_anim()
  if active_timer and not active_timer:is_closing() then
    active_timer:stop()
    active_timer:close()
  end
  active_timer = nil
end

local function apply_final_metal()
  local c = require("config.palette").colors
  vim.api.nvim_set_hl(0, "SnacksMetalEdge", { fg = "#d8f5ba", bg = c.bg, bold = true })
  vim.api.nvim_set_hl(0, "SnacksMetalFace", { fg = c.green, bg = c.bg, bold = true })
  vim.api.nvim_set_hl(0, "SnacksMetalBevel", { fg = "#789950", bg = c.bg, bold = true })
  vim.api.nvim_set_hl(0, "SnacksMetalSide", { fg = "#4a6336", bg = c.bg })
end

local function run_metal_emergence(buf)
  stop_anim()
  local palette = require("config.palette")
  if not palette.is_monokai() then
    return
  end
  local c = palette.colors

  local reduced = vim.env.NVIM_REDUCED_MOTION == "1"
    or vim.env.NVIM_RICE_PROFILE == "lightweight"
    or vim.g.snacks_animate == false

  if reduced then
    apply_final_metal()
    return
  end

  -- Staged emergence from dark metal shadow -> chiseled steel ignition -> specular rim catch (~540ms).
  vim.api.nvim_set_hl(0, "SnacksMetalEdge", { fg = "#24301f", bg = c.bg })
  vim.api.nvim_set_hl(0, "SnacksMetalFace", { fg = "#1c2618", bg = c.bg })
  vim.api.nvim_set_hl(0, "SnacksMetalBevel", { fg = "#171f14", bg = c.bg })
  vim.api.nvim_set_hl(0, "SnacksMetalSide", { fg = "#131a10", bg = c.bg })

  local timer = vim.uv.new_timer()
  if not timer then
    apply_final_metal()
    return
  end
  active_timer = timer

  if buf and vim.api.nvim_buf_is_valid(buf) then
    vim.api.nvim_create_autocmd({ "BufWipeout", "BufUnload" }, {
      buffer = buf,
      once = true,
      callback = function()
        stop_anim()
        apply_final_metal()
      end,
    })
  end

  local stages = {
    function()
      vim.api.nvim_set_hl(0, "SnacksMetalSide", { fg = "#34452b", bg = c.bg })
      vim.api.nvim_set_hl(0, "SnacksMetalBevel", { fg = "#4a6336", bg = c.bg })
      vim.api.nvim_set_hl(0, "SnacksMetalFace", { fg = "#536b3d", bg = c.bg, bold = true })
      vim.api.nvim_set_hl(0, "SnacksMetalEdge", { fg = "#789950", bg = c.bg, bold = true })
    end,
    function()
      vim.api.nvim_set_hl(0, "SnacksMetalSide", { fg = "#4a6336", bg = c.bg })
      vim.api.nvim_set_hl(0, "SnacksMetalBevel", { fg = "#789950", bg = c.bg, bold = true })
      vim.api.nvim_set_hl(0, "SnacksMetalFace", { fg = c.green, bg = c.bg, bold = true })
      vim.api.nvim_set_hl(0, "SnacksMetalEdge", { fg = "#ebfce0", bg = c.bg, bold = true })
    end,
    function()
      apply_final_metal()
      stop_anim()
    end,
  }

  local idx = 0
  timer:start(
    140,
    180,
    vim.schedule_wrap(function()
      idx = idx + 1
      if stages[idx] then
        stages[idx]()
      else
        apply_final_metal()
        stop_anim()
      end
    end)
  )
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("rice_dashboard_sweep", { clear = true }),
  pattern = "snacks_dashboard",
  callback = function(ev)
    run_metal_emergence(ev.buf)
  end,
})

return {
  "folke/snacks.nvim",
  opts = {
    dashboard = {
      width = 72,
      preset = {
        keys = {
          { icon = " ", key = "f", desc = "Find files", action = ":lua Snacks.dashboard.pick('files')" },
          { icon = " ", key = "g", desc = "Search text", action = ":lua Snacks.dashboard.pick('live_grep')" },
          { icon = "󰉋 ", key = "p", desc = "Open project", action = ":lua Snacks.picker.projects()" },
          { icon = " ", key = "r", desc = "Recent files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
          { icon = " ", key = "s", desc = "Restore session", section = "session" },
          { icon = " ", key = "n", desc = "New buffer", action = ":ene | startinsert" },
          { icon = "󰙅 ", key = "w", desc = "Workspace picker", action = ":lua require('config.workspaces').pick()" },
          { icon = "󰣇 ", key = "m", desc = "Toggle Rice profile", action = ":lua require('config.rice').toggle_profile()" },
          {
            icon = " ",
            key = "c",
            desc = "Edit configuration",
            action = ":lua Snacks.dashboard.pick('files', { cwd = vim.fn.stdpath('config') })",
          },
          { icon = " ", key = "x", desc = "LazyVim extras", action = ":LazyExtras" },
          { icon = "󰒲 ", key = "l", desc = "Plugins", action = ":Lazy" },
          { icon = " ", key = "q", desc = "Quit", action = ":qa" },
        },
      },
      formats = {
        desc = function(item)
          if not item.key then
            return { item.desc, hl = "desc" }
          end
          return {
            { "[" .. item.key .. "]", width = 5, hl = "key" },
            { item.desc, hl = "desc" },
          }
        end,
        key = function(item)
          return { item.desc and "" or item.key, hl = "key" }
        end,
      },
      sections = {
        build_header_section(),
        build_divider(),
        { section = "keys", indent = 15, gap = 0, padding = 1 },
        { section = "recent_files", title = "Recent", limit = 3, indent = 15, padding = 1 },
        { section = "startup", padding = 1 },
        {
          align = "center",
          text = {
            { "ULTRA BLACK MONOKAI", hl = "SnacksDashboardSpecial" },
            { "  ·  ", hl = "SnacksDashboardRule" },
            {
              vim.env.NVIM_RICE_PROFILE == "lightweight" and "LIGHTWEIGHT" or "FULL RICE",
              hl = "SnacksDashboardIcon",
            },
            { "  ·  ", hl = "SnacksDashboardRule" },
            {
              vim.env.NVIM_REDUCED_MOTION == "1" and "REDUCED MOTION" or "FULL MOTION",
              hl = "SnacksDashboardFooter",
            },
          },
        },
      },
    },
  },
}
