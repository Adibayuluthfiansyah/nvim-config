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
