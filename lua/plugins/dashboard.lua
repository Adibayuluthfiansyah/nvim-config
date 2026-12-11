return {
  "folke/snacks.nvim",
  opts = {
    dashboard = {
      width = 68,
      preset = {
        -- Original artwork from LazyVim v16.0.2 (0fa4a847929fc).
        header = [[
██╗      █████╗ ███████╗██╗   ██╗██╗   ██╗██╗███╗   ███╗          Z
██║     ██╔══██╗╚══███╔╝╚██╗ ██╔╝██║   ██║██║████╗ ████║      Z
██║     ███████║  ███╔╝  ╚████╔╝ ██║   ██║██║██╔████╔██║   z
██║     ██╔══██║ ███╔╝    ╚██╔╝  ╚██╗ ██╔╝██║██║╚██╔╝██║ z
███████╗██║  ██║███████╗   ██║    ╚████╔╝ ██║██║ ╚═╝ ██║
╚══════╝╚═╝  ╚═╝╚══════╝   ╚═╝     ╚═══╝  ╚═╝╚═╝     ╚═╝
]],
        keys = {
          { icon = " ", key = "f", desc = "Find files", action = ":lua Snacks.dashboard.pick('files')" },
          { icon = " ", key = "g", desc = "Search text", action = ":lua Snacks.dashboard.pick('live_grep')" },
          { icon = "󰉋 ", key = "p", desc = "Open project", action = ":lua Snacks.picker.projects()" },
          { icon = " ", key = "r", desc = "Recent files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
          { icon = " ", key = "s", desc = "Restore session", section = "session" },
          { icon = " ", key = "n", desc = "New buffer", action = ":ene | startinsert" },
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
        header = { "%s", align = "left" },
        desc = function(item)
          if not item.key then
            return { item.desc, hl = "desc" }
          end
          return {
            { item.key, width = 3, hl = "key" },
            { item.desc, hl = "desc" },
          }
        end,
        key = function(item)
          return { item.desc and "" or item.key, hl = "key" }
        end,
      },
      sections = {
        { section = "header", padding = 1 },
        { section = "keys", indent = 16, padding = 1 },
        { section = "recent_files", limit = 2, indent = 16, padding = 1 },
        { section = "startup" },
      },
    },
  },
}
