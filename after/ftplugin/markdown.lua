local undo = vim.b.undo_ftplugin or ""
local duplicate = '\n sil! exe "nunmap <buffer> ]]" | sil! exe "nunmap <buffer> [["'
if undo:find("|sil! nunmap <buffer> [[|sil! nunmap <buffer> ]]", 1, true) then
  local first, last = undo:find(duplicate, 1, true)
  if first then
    vim.b.undo_ftplugin = undo:sub(1, first - 1) .. undo:sub(last + 1)
  end
end
