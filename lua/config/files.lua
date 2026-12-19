local M = {}
local api = vim.api
local file_hl = {
  cpp = "HorizonCpp",
  cc = "HorizonCpp",
  cxx = "HorizonCpp",
  hpp = "HorizonHeader",
  ts = "HorizonTypeScript",
  tsx = "HorizonTypeScript",
  mts = "HorizonTypeScript",
  cts = "HorizonTypeScript",
  js = "HorizonJavaScript",
  jsx = "HorizonJavaScript",
  mjs = "HorizonJavaScript",
  cjs = "HorizonJavaScript",
  py = "HorizonPython",
  go = "HorizonGo",
  rs = "HorizonRust",
  md = "HorizonDoc",
}
local function icon(item, original)
  if item.dir then
    if item.open then
      return "", "HorizonFolder"
    end
    return "", "HorizonClosed"
  end
  local name = vim.fs.basename(item.file)
  local ext = name:match("%.([^.]+)$")
  if name:match("^test_") or name:match("_test%.") or name:match("%.test%.") then
    return "", "HorizonTest"
  end
  if ext == "c" then
    return "C", "HorizonSource"
  end
  if ext == "h" then
    return "H", "HorizonHeader"
  end
  return vim.trim(original), file_hl[ext] or "HorizonConfig"
end

-- Keep Snacks' path truncation, match fields, symlinks and status extmarks.
function M.format(item, picker)
  local chunks = Snacks.picker.format.file(item, picker)
  if not item.file then
    return chunks
  end
  local tree = picker.opts.source == "explorer"
  local current = tree
    and api.nvim_win_is_valid(picker.main)
    and api.nvim_buf_get_name(api.nvim_win_get_buf(picker.main))
  local active = current == item.file
  local ancestor = current and item.dir and vim.startswith(current, item.file .. "/")
  -- Snacks can prepend diagnostic and Git glyphs. Only restyle the file icon.
  local icon_index
  if picker.opts.icons.files.enabled ~= false and item.buftype ~= "terminal" then
    for i, part in ipairs(chunks) do
      if part.field == "file" or part.resolve then
        icon_index = i - 1
        break
      end
    end
  end
  for i, part in ipairs(chunks) do
    if part[2] == "SnacksPickerTree" then
      local chain, node = {}, item
      while node.parent and node.parent.parent do
        table.insert(
          chain,
          1,
          node == item and (node.last and "└─ " or "├─ ") or (node.last and "   " or "│  ")
        )
        node = node.parent
      end
      part[1], part[2] = table.concat(chain), active and "HorizonPin" or "HorizonBranch"
    elseif i == icon_index and part.virtual then
      local sym, hl = icon(item, part[1])
      part[1], part[2] = Snacks.picker.util.align(sym, 3), hl
    elseif tree and part.field == "file" then
      if active then
        part[2] = "HorizonActive"
      elseif item.dir and not item.parent then
        part[2] = "HorizonRoot"
      elseif ancestor then
        part[2] = "HorizonParent"
      elseif part[2] == "SnacksPickerPathIgnored" then
        if icon_index and chunks[icon_index].virtual then
          chunks[icon_index][2] = "SnacksPickerPathIgnored"
        end
      elseif item.dir then
        part[2] = item.open and "HorizonDir" or "HorizonClosedDir"
      elseif part[2] == "SnacksPickerFile" then
        part[2] = "HorizonFile"
      end
    end
  end
  if tree then
    table.insert(chunks, 1, { active and "▎" or " ", "HorizonPin", virtual = true })
  end
  return chunks
end

function M.layout()
  if vim.o.columns < 92 then
    return {
      preview = false,
      layout = {
        box = "vertical",
        width = math.min(37, vim.o.columns - 4),
        height = 0.8,
        backdrop = false,
        border = "rounded",
        col = 1,
        { win = "input", height = 1, border = "bottom", title = " Files ", title_pos = "left" },
        { win = "list", border = "none" },
      },
    }
  end
  return { preset = "sidebar", preview = false, layout = { width = 28, min_width = 26 } }
end
return M
