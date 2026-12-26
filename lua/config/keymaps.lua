-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Reserve <leader>ur for the Rice controls.
vim.keymap.del("n", "<leader>ur")
vim.keymap.set("n", "<leader>uR", "<Cmd>nohlsearch<Bar>diffupdate<Bar>normal! <C-L><CR>", {
  desc = "Redraw / Clear hlsearch / Diff Update",
})

require("config.folding").setup()
require("config.workspaces").setup()
require("config.rice").setup()

vim.keymap.set("n", "<leader>fS", function()
  Snacks.terminal.focus(nil, {
    cwd = LazyVim.root(),
    count = 2,
    win = { position = "float", border = "rounded", width = 0.82, height = 0.75 },
  })
end, { desc = "Floating Terminal (Root Dir)" })

for key, name in pairs({
  r = "run",
  b = "build",
  f = "file",
  t = "test",
  n = "nearest",
  l = "lint",
  F = "format",
  a = "again",
  s = "stop",
  o = "output",
  p = "pick",
}) do
  vim.keymap.set("n", "<leader>r" .. key, function()
    local tasks = require("config.tasks")
    if name == "stop" or name == "output" or name == "pick" then
      tasks[name]()
    else
      tasks.run(name)
    end
  end, { desc = "Task: " .. name })
end

vim.keymap.set("n", "<leader>rh", "<cmd>checkhealth horizon<cr>", { desc = "Project Health" })
for key, direction in pairs({ ["<leader>tj"] = "next", ["<leader>tk"] = "prev" }) do
  vim.keymap.set("n", key, function()
    require("neotest").jump[direction]({ status = "failed" })
  end, { desc = direction == "next" and "Next Failed Test" or "Previous Failed Test" })
end
