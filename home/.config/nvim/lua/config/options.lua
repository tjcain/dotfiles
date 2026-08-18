-- Editor settings. Grouped by what they affect.
local opt = vim.opt

-- --- interface --------------------------------------------------------------
opt.number = true
opt.relativenumber = true      -- jump N lines with 5j instead of counting
opt.signcolumn = "yes"         -- always on, so text doesn't jitter when a sign appears
opt.cursorline = true
opt.termguicolors = true
opt.showmode = false           -- the statusline already shows it
opt.scrolloff = 8              -- keep 8 lines of context above and below
opt.sidescrolloff = 8
opt.wrap = false
opt.list = true                -- show whitespace...
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }  -- ...like this
opt.splitright = true          -- new splits go right and below, not left and above
opt.splitbelow = true
opt.splitkeep = "screen"       -- don't scroll the existing window when splitting
opt.winborder = "rounded"      -- rounded borders on floats (0.11+)
opt.pumheight = 10             -- cap the completion popup height
opt.cmdheight = 1
opt.laststatus = 3             -- one statusline across all splits

-- --- editing ----------------------------------------------------------------
opt.expandtab = true           -- spaces, not tabs...
opt.tabstop = 2                -- ...2 by default; per-language overrides are in autocmds.lua
opt.shiftwidth = 2
opt.softtabstop = 2
opt.smartindent = true
opt.breakindent = true
opt.virtualedit = "block"      -- let visual block select past end of line
opt.completeopt = "menu,menuone,noselect"
opt.confirm = true             -- ask to save rather than refusing to quit

-- --- search -----------------------------------------------------------------
opt.ignorecase = true
opt.smartcase = true           -- ...unless you typed a capital
opt.incsearch = true
opt.hlsearch = true
opt.inccommand = "split"       -- live preview of :%s/// in a split

-- --- files and history ------------------------------------------------------
opt.swapfile = false
opt.backup = false
opt.undofile = true            -- undo survives closing the file
opt.undolevels = 10000
opt.updatetime = 200           -- how long before CursorHold fires (diagnostics, git signs)
opt.timeoutlen = 400           -- how long to wait for a mapping to complete
opt.autoread = true

-- --- behaviour --------------------------------------------------------------
opt.mouse = "a"
opt.clipboard = "unnamedplus"  -- share the system clipboard; works over ssh via OSC52
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldlevel = 99             -- start with everything unfolded
opt.foldtext = ""
opt.spelllang = { "en_gb" }
opt.shortmess:append({ W = true, I = true, c = true, C = true })

-- Over ssh, route the clipboard through OSC52 so yanking reaches your local
-- machine. Locally, let Neovim pick the native provider.
if vim.env.SSH_TTY then
  vim.g.clipboard = {
    name = "OSC 52",
    copy = {
      ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
      ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
    },
    paste = {
      ["+"] = require("vim.ui.clipboard.osc52").paste("+"),
      ["*"] = require("vim.ui.clipboard.osc52").paste("*"),
    },
  }
end

-- Diagnostics: virtual text off by default (it pushes code around); the line
-- under the cursor is shown in a float via <leader>e, and signs mark the rest.
vim.diagnostic.config({
  virtual_text = { spacing = 2, prefix = "●", severity = { min = vim.diagnostic.severity.WARN } },
  severity_sort = true,
  underline = true,
  update_in_insert = false,
  float = { border = "rounded", source = true },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "󰅚 ",
      [vim.diagnostic.severity.WARN]  = "󰀪 ",
      [vim.diagnostic.severity.INFO]  = "󰋽 ",
      [vim.diagnostic.severity.HINT]  = "󰌶 ",
    },
  },
})
