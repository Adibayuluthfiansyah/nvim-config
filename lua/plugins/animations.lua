local palette = require("config.palette")
local c = palette.colors
local native_motion = vim.g.neovide ~= nil
local reduced_motion = vim.env.NVIM_REDUCED_MOTION == "1" or vim.env.NVIM_RICE_PROFILE == "lightweight"

return {
  {
    "sphamba/smear-cursor.nvim",
    event = "VeryLazy",
    cond = not native_motion,
    opts = {
      enabled = not reduced_motion,
      cursor_color = c.green,
      hide_target_hack = true,
      smear_between_buffers = true,
      smear_to_cmd = false,
      smear_insert_mode = true,
      smear_terminal_mode = false,
      stiffness = 0.48,
      trailing_stiffness = 0.28,
      anticipation = 0.08,
      damping = 0.8,
      gradient_exponent = 0.7,
      max_length = 16,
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
        resize = { timing = timing({ duration = 65, unit = "total" }) },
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
        animate = { duration = { step = 10, total = 120 }, easing = "outQuad" },
        animate_repeat = { delay = 100, duration = { step = 8, total = 48 }, easing = "linear" },
        filter = function(buf)
          return vim.g.snacks_scroll ~= false
            and vim.b[buf].snacks_scroll ~= false
            and vim.bo[buf].buftype == ""
            and vim.bo[buf].filetype ~= "bigfile"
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
          enabled = not native_motion and not reduced_motion,
          duration = { step = 12, total = 110 },
        },
        filter = function(buf)
          return vim.g.snacks_indent ~= false
            and vim.b[buf].snacks_indent ~= false
            and vim.bo[buf].buftype == ""
            and vim.bo[buf].filetype ~= "bigfile"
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
      refresh_interval_ms = 8,
      overwrite = {
        auto_map = true,
        yank = {
          enabled = true,
          default_animation = {
            name = "fade",
            settings = {
              from_color = c.yellow,
              to_color = c.bg,
              max_duration = 180,
              min_duration = 120,
            },
          },
        },
        paste = {
          -- Disabled so yanky.nvim paste-ring (p/P) stays 100% intact.
          enabled = false,
        },
        search = {
          enabled = true,
          default_animation = {
            name = "pulse",
            settings = {
              from_color = c.orange,
              to_color = c.bg,
              max_duration = 180,
              pulse_count = 1,
              intensity = 1.05,
            },
          },
        },
        undo = {
          enabled = true,
          default_animation = {
            name = "fade",
            settings = {
              from_color = c.pink,
              to_color = c.bg,
              max_duration = 180,
              min_duration = 120,
            },
          },
        },
        redo = {
          enabled = true,
          default_animation = {
            name = "fade",
            settings = {
              from_color = c.cyan,
              to_color = c.bg,
              max_duration = 180,
              min_duration = 120,
            },
          },
        },
      },
    },
  },
}
