local performance = require("config.performance")
local native_motion = vim.g.neovide ~= nil
local reduced_motion = vim.env.NVIM_REDUCED_MOTION == "1" or vim.env.NVIM_RICE_PROFILE == "lightweight"

local function edit_fade(group)
  return {
    enabled = true,
    default_animation = {
      name = "fade",
      settings = {
        from_color = group,
        to_color = "SnacksDashboardNormal",
        max_duration = 120,
        min_duration = 72,
      },
    },
  }
end

return {
  {
    "gbprod/yanky.nvim",
    optional = true,
    opts = { highlight = { on_put = true, on_yank = false, timer = 110 } },
  },
  {
    "sphamba/smear-cursor.nvim",
    event = "VeryLazy",
    cond = not native_motion,
    config = function(_, opts)
      local smear = require("smear_cursor")
      smear.setup(opts)
      local paused = false
      vim.api.nvim_create_autocmd("ModeChanged", {
        group = vim.api.nvim_create_augroup("horizon_cursor", { clear = true }),
        pattern = { "*:i*", "i*:*" },
        callback = function()
          local insert = vim.v.event.new_mode:sub(1, 1) == "i"
          if insert and smear.enabled and not smear.smear_insert_mode and smear.cursor_color == "none" then
            smear.cursor_color = "Cursor"
            paused = true
          elseif not insert and paused then
            if smear.cursor_color == "Cursor" then
              smear.cursor_color = "none"
            end
            paused = false
          end
        end,
      })
    end,
    opts = {
      enabled = not reduced_motion and not require("config.rice").native_trail(),
      hide_target_hack = true,
      smear_between_buffers = false,
      smear_to_cmd = false,
      smear_insert_mode = false,
      smear_terminal_mode = false,
      stiffness = 0.48,
      trailing_stiffness = 0.28,
      anticipation = 0.08,
      damping = 0.8,
      gradient_exponent = 0.7,
      max_length = 5,
      max_length_insert_mode = 1.5,
      max_kept_windows = 12,
      filetypes_disabled = {
        "bigfile",
        "snacks_dashboard",
        "snacks_picker_input",
        "snacks_picker_list",
        "snacks_picker_preview",
        "snacks_terminal",
      },
    },
  },
  {
    "nvim-mini/mini.animate",
    event = { "LazyFile", "WinNew" },
    cond = not native_motion,
    opts = function()
      local animate = require("mini.animate")
      local timing = animate.gen_timing.linear
      local transition = {
        timing = timing({ duration = 65, unit = "total" }),
        winconfig = animate.gen_winconfig.static({ n_steps = 5 }),
        winblend = function(step, count)
          return math.floor(85 + 15 * step / count)
        end,
      }
      return {
        cursor = { enable = false },
        scroll = { enable = false },
        resize = { enable = false }, -- Keep dragged separators under the pointer.
        open = transition,
        close = vim.deepcopy(transition),
      }
    end,
  },
  {
    "folke/snacks.nvim",
    opts = {
      scroll = {
        enabled = not native_motion,
        animate = { duration = { step = 9, total = 100 }, easing = "outQuad" },
        animate_repeat = { delay = 100, duration = { step = 6, total = 32 }, easing = "linear" },
        filter = function(buf)
          return vim.g.snacks_scroll ~= false
            and vim.b[buf].snacks_scroll ~= false
            and vim.bo[buf].buftype == ""
            and not performance.huge(buf)
        end,
      },
      indent = {
        indent = {
          enabled = true,
          char = "│",
          only_current = false,
          hl = "SnacksIndent",
        },
        scope = {
          enabled = true,
          only_current = true,
          hl = "SnacksIndentScope",
        },
        chunk = {
          enabled = true,
          only_current = true,
          priority = 200,
          hl = "SnacksIndentChunk",
          char = {
            corner_top = "╭",
            corner_bottom = "╰",
            horizontal = "─",
            vertical = "│",
            arrow = "▸",
          },
        },
        animate = {
          enabled = not native_motion and require("config.rice").motion_level() == "full",
          duration = { step = 8, total = 72 },
        },
        filter = function(buf)
          local ft = vim.bo[buf].filetype
          return vim.g.snacks_indent ~= false
            and vim.b[buf].snacks_indent ~= false
            and vim.bo[buf].buftype == ""
            and ft ~= ""
            and not performance.huge(buf)
            and ft ~= "text"
            and ft ~= "markdown"
            and ft ~= "help"
            and ft ~= "snacks_picker_preview"
        end,
      },
    },
  },
  {
    "rachartier/tiny-glimmer.nvim",
    event = "VeryLazy",
    priority = 10,
    opts = {
      enabled = not reduced_motion,
      disable_warnings = true,
      refresh_interval_ms = 16,
      overwrite = {
        auto_map = false,
        yank = edit_fade("HorizonYank"),
        paste = {
          -- Yanky owns p/P and range feedback.
          enabled = false,
        },
        -- The search hook clears CurSearch, including in Reduced Motion.
        search = { enabled = false },
        -- Native history runs synchronously in config.autocmds.
        undo = { enabled = false },
        redo = { enabled = false },
      },
    },
  },
}
