-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

Snacks.toggle({
  name = "Editor animations",
  get = function()
    return vim.g.snacks_animate ~= false
  end,
  set = function(enabled)
    vim.g.snacks_animate = enabled
    vim.g.minianimate_disable = not enabled
    if package.loaded.smear_cursor then
      require("smear_cursor").enabled = enabled
    end
  end,
}):map("<leader>ua")

vim.keymap.set("n", "<leader>fS", function()
  Snacks.terminal.focus(nil, {
    cwd = LazyVim.root(),
    count = 2,
    win = { position = "float", border = "rounded", width = 0.82, height = 0.75 },
  })
end, { desc = "Floating Terminal (Root Dir)" })
