local native_motion = vim.g.neovide ~= nil

return {
  {
    "sphamba/smear-cursor.nvim",
    event = "VeryLazy",
    cond = not native_motion,
    opts = {
      enabled = vim.env.NVIM_REDUCED_MOTION ~= "1",
      cursor_color = "#a9dc76",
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
        indent = { only_current = true },
        scope = { only_current = true },
        animate = { enabled = not native_motion, duration = { step = 12, total = 110 } },
        filter = function(buf)
          return vim.g.snacks_indent ~= false
            and vim.b[buf].snacks_indent ~= false
            and vim.bo[buf].buftype == ""
            and vim.bo[buf].filetype ~= "bigfile"
        end,
      },
    },
  },
}
