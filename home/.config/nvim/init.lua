-- Neovim entry point.
--
--   lua/config/options.lua   settings
--   lua/config/keymaps.lua   keymaps that don't belong to a plugin
--   lua/config/autocmds.lua  automatic behaviour
--   lua/plugins/*.lua        one file per concern, auto-loaded by lazy.nvim
--
-- Nothing here is a framework. Every plugin is declared explicitly, so if
-- something behaves unexpectedly, the line that caused it is in this repo.

-- Leader must be set before lazy.nvim loads, or mappings attach to the wrong key.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("config.options")
require("config.keymaps")
require("config.autocmds")

-- Bootstrap lazy.nvim on first launch.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local out = vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({ { "Failed to clone lazy.nvim:\n", "ErrorMsg" }, { out, "WarningMsg" } }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = { { import = "plugins" } },
  defaults = { lazy = true },
  install = { colorscheme = { "rose-pine" } },
  checker = { enabled = true, notify = false },   -- check for updates, quietly
  change_detection = { notify = false },
  performance = {
    rtp = {
      -- Disable built-in plugins that nothing here uses.
      disabled_plugins = { "gzip", "tarPlugin", "tohtml", "tutor", "zipPlugin", "netrwPlugin" },
    },
  },
})
