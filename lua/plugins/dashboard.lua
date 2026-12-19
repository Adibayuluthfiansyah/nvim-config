return {
  "folke/snacks.nvim",
  opts = {
    dashboard = {
      sections = {
        function(d)
          return require("config.orbit").render(d)
        end,
      },
      preset = {
        keys = {
          { icon = "", key = "f", desc = "Find files", action = ":lua Snacks.dashboard.pick('files')" },
          { icon = "󰱼", key = "g", desc = "Search text", action = ":lua Snacks.dashboard.pick('live_grep')" },
          { icon = "", key = "p", desc = "Projects", action = ":lua Snacks.picker.projects()" },
          { icon = "", key = "r", desc = "Recent files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
          { icon = " ", key = "s", desc = "Restore session", section = "session" },
          { icon = "", key = "n", desc = "New buffer", action = ":ene | startinsert" },
          { icon = "", key = "w", desc = "Workspaces", action = ":lua require('config.workspaces').pick()" },
          { icon = "", key = "m", desc = "Rice profile", action = ":lua require('config.rice').toggle_profile()" },
          {
            icon = "",
            key = "c",
            desc = "Edit config",
            action = ":lua Snacks.dashboard.pick('files', { cwd = vim.fn.stdpath('config') })",
          },
          { icon = "", key = "x", desc = "Lazy extras", action = ":LazyExtras" },
          { icon = "", key = "l", desc = "Plugins", action = ":Lazy" },
          { icon = "", key = "q", desc = "Quit", action = ":qa" },
        },
      },
    },
  },
}
