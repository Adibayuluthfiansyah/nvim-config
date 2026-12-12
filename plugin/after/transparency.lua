local function apply_transparency()
  if vim.env.NVIM_THEME ~= "omarchy" or vim.g.colors_name == "monokai-pro" then
    return
  end

  local function make_transparent(name)
    local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
    if ok and next(hl) ~= nil then
      hl.bg = nil
      vim.api.nvim_set_hl(0, name, hl)
    end
  end

  local groups = {
    "Normal",
    "NormalFloat",
    "FloatBorder",
    "Pmenu",
    "Terminal",
    "EndOfBuffer",
    "FoldColumn",
    "Folded",
    "SignColumn",
    "LineNr",
    "CursorLineNr",
    "NormalNC",
    "WhichKeyFloat",
  }

  for _, name in ipairs(groups) do
    make_transparent(name)
  end
end

apply_transparency()
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("omarchy_transparency", { clear = true }),
  callback = apply_transparency,
})
