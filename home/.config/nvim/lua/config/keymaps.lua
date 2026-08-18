-- Keymaps that aren't owned by a plugin. Plugin keymaps live with their plugin
-- spec, so you can always find a mapping by finding the thing it drives.
--
-- Leader is <space>.

local map = vim.keymap.set

-- --- the basics -------------------------------------------------------------
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Write" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Quit" })
map("n", "<leader>Q", "<cmd>qall!<cr>", { desc = "Quit all, discarding changes" })

-- --- movement ---------------------------------------------------------------
-- Move by visual line when a line is wrapped, but keep j/k linewise for counts
-- so that 5j still means five real lines.
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

-- Keep the cursor centred when jumping half a page or through search results,
-- so you never lose your place.
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")

-- --- windows ----------------------------------------------------------------
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })
map("n", "<leader>-", "<cmd>split<cr>", { desc = "Split horizontal" })
map("n", "<leader>|", "<cmd>vsplit<cr>", { desc = "Split vertical" })
map("n", "<C-Up>", "<cmd>resize +2<cr>")
map("n", "<C-Down>", "<cmd>resize -2<cr>")
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>")
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>")

-- --- buffers ----------------------------------------------------------------
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Delete buffer" })
map("n", "<leader><leader>", "<c-^>", { desc = "Last buffer" })

-- --- editing ----------------------------------------------------------------
-- Move the selected lines up and down, re-indenting as they go.
map("v", "J", ":m '>+1<cr>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<cr>gv=gv", { desc = "Move selection up" })
-- Stay in visual mode when indenting, so you can press > twice.
map("v", "<", "<gv")
map("v", ">", ">gv")
-- Paste over a selection without losing what you had yanked.
map("x", "<leader>p", [["_dP]], { desc = "Paste without clobbering register" })
-- Delete to the black hole register.
map({ "n", "v" }, "<leader>D", [["_d]], { desc = "Delete without yanking" })
-- Yank to the system clipboard explicitly.
map({ "n", "v" }, "<leader>y", [["+y]], { desc = "Yank to system clipboard" })
map("n", "<leader>Y", [["+Y]], { desc = "Yank line to system clipboard" })
-- Rename the word under the cursor throughout the file, then . to repeat.
map("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Substitute word under cursor" })
-- Make the current file executable.
map("n", "<leader>X", "<cmd>!chmod +x %<cr>", { silent = true, desc = "chmod +x this file" })

-- --- diagnostics ------------------------------------------------------------
map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show diagnostic" })
map("n", "<leader>xl", vim.diagnostic.setloclist, { desc = "Diagnostics to loclist" })
map("n", "[d", function() vim.diagnostic.jump({ count = -1 }) end, { desc = "Previous diagnostic" })
map("n", "]d", function() vim.diagnostic.jump({ count = 1 }) end, { desc = "Next diagnostic" })

-- --- quickfix ---------------------------------------------------------------
map("n", "[q", "<cmd>cprevious<cr>", { desc = "Previous quickfix" })
map("n", "]q", "<cmd>cnext<cr>", { desc = "Next quickfix" })
map("n", "<leader>xq", "<cmd>copen<cr>", { desc = "Open quickfix" })

-- --- terminal ---------------------------------------------------------------
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Leave terminal mode" })

-- --- running tests ----------------------------------------------------------
-- Deliberately simple: work out the right command for this filetype and run it
-- in a split terminal. No test-runner plugin to learn, and the command shown is
-- the same one you'd type in a real interview.
local function run_test(scope)
  local ft = vim.bo.filetype
  local file = vim.fn.expand("%")
  local cmds = {
    go     = { all = "go test ./...",             file = "go test ./" .. vim.fn.expand("%:h") },
    python = { all = "pytest",                     file = "pytest " .. file },
    typescript = { all = "npm test",               file = "npx vitest run " .. file },
    javascript = { all = "npm test",               file = "npx vitest run " .. file },
    dart   = { all = "fvm flutter test",           file = "fvm flutter test " .. file },
    rust   = { all = "cargo test",                 file = "cargo test" },
  }
  local c = cmds[ft]
  if not c then
    vim.notify("No test command configured for filetype: " .. ft, vim.log.levels.WARN)
    return
  end
  vim.cmd("botright 15split | terminal " .. c[scope])
  vim.cmd("startinsert")
end

map("n", "<leader>tt", function() run_test("file") end, { desc = "Test this file" })
map("n", "<leader>ta", function() run_test("all") end, { desc = "Test everything" })
