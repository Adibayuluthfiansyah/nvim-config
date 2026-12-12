local config_dir = vim.fn.stdpath("config")
local plugin_root = vim.fn.stdpath("data") .. "/lazy"
local lazypath = plugin_root .. "/lazy.nvim"
local lazyvim_path = plugin_root .. "/LazyVim"
if not vim.uv.fs_stat(lazypath) or not vim.uv.fs_stat(lazyvim_path) then
  local lockfile = config_dir .. "/lazy-lock.json"
  local ok_read, lines = pcall(vim.fn.readfile, lockfile)
  local ok_json, lock = false, nil
  if ok_read then
    ok_json, lock = pcall(vim.json.decode, table.concat(lines, "\n"))
  end
  if not ok_json or type(lock) ~= "table" then
    vim.api.nvim_echo({ { "Failed to read or parse " .. lockfile, "ErrorMsg" } }, true, {})
    os.exit(1)
  end

  local function bootstrap(name, repo, path)
    if vim.uv.fs_stat(path) then
      return
    end
    local pin = assert(lock[name], "Missing bootstrap pin for " .. name)
    local temporary = path .. ".bootstrap-" .. vim.fn.getpid()
    local output = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch", pin.branch, repo, temporary })
    if vim.v.shell_error == 0 then
      output = vim.fn.system({ "git", "-C", temporary, "checkout", "--detach", pin.commit })
      if vim.v.shell_error == 0 then
        local renamed, err = vim.uv.fs_rename(temporary, path)
        if renamed then
          return
        end
        output = err
      end
    end
    vim.fn.delete(temporary, "rf")
    if vim.uv.fs_stat(path) then
      return
    end
    vim.api.nvim_echo({ { "Failed to bootstrap " .. name .. ":\n" .. tostring(output or "unknown error"), "ErrorMsg" } }, true, {})
    os.exit(1)
  end

  bootstrap("lazy.nvim", "https://github.com/folke/lazy.nvim.git", lazypath)
  -- Resolve all LazyVim extras before lazy.nvim writes the lockfile on first install.
  bootstrap("LazyVim", "https://github.com/LazyVim/LazyVim.git", lazyvim_path)
end
vim.opt.rtp:prepend(lazypath)

local extras_path = config_dir .. "/lazyvim.json"
local extras_defaults = config_dir .. "/lazyvim.defaults.json"
if not vim.uv.fs_lstat(extras_path) and vim.fn.filereadable(extras_defaults) == 1 then
  -- LazyVim owns the active file after first startup.
  vim.uv.fs_copyfile(extras_defaults, extras_path, { excl = true })
end

require("lazy").setup({
  spec = {
    -- add LazyVim and import its plugins
    { "LazyVim/LazyVim", import = "lazyvim.plugins" },
    { import = "config.specs" },
    {
      import = "plugins.theme",
      enabled = function()
        return vim.env.NVIM_THEME == "omarchy" and vim.fn.filereadable(config_dir .. "/lua/plugins/theme.lua") == 1
      end,
    },
  },
  defaults = {
    -- By default, only LazyVim plugins will be lazy-loaded. Your custom plugins will load during startup.
    -- If you know what you're doing, you can set this to `true` to have all your custom plugins lazy-loaded by default.
    lazy = false,
    -- It's recommended to leave version=false for now, since a lot the plugin that support versioning,
    -- have outdated releases, which may break your Neovim install.
    version = false, -- always use the latest git commit
    -- version = "*", -- try installing the latest stable version for plugins that support semver
  },
  install = { colorscheme = { "habamax" } },
  checker = { enabled = false },
  performance = {
    rtp = {
      -- disable some rtp plugins
      disabled_plugins = {
        "gzip",
        -- "matchit",
        -- "matchparen",
        -- "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
