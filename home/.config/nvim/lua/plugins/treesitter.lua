-- Treesitter: real syntax awareness. Accurate highlighting, indentation, folds,
-- and structural text objects (change inside a function, select a class).
--
-- This uses the `main` branch, not `master`. master is the long-standing module
-- based version, and its README states it supports Neovim 0.10-0.11 only: on
-- 0.12 its markdown injection directive crashes on any fenced code block with a
-- language tag. main is the rewrite for 0.11+, and it is deliberately smaller:
-- no module system, no setup table of features. You install parsers, then start
-- the highlighter yourself. The autocmd below is that "yourself".
return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,        -- main is not designed to be lazy-loaded
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup()

      local languages = {
        "go", "gomod", "gosum", "gowork",
        "typescript", "tsx", "javascript", "json",   -- jsonc uses the json parser
        "python",
        "dart",
        "markdown", "markdown_inline",
        "lua", "vim", "vimdoc", "query",
        "bash", "yaml", "toml", "sql", "dockerfile", "gitcommit", "diff", "html", "css",
      }

      -- install() is async and skips anything already present, so this is cheap
      -- on every start after the first.
      require("nvim-treesitter").install(languages)

      -- Indentation via treesitter is still experimental, and it is noticeably
      -- wrong on Dart's deeply nested widget trees. Everything else gets it.
      local no_indent = { dart = true }

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("tjc_treesitter", { clear = true }),
        callback = function(event)
          local ft = vim.bo[event.buf].filetype
          local lang = vim.treesitter.language.get_lang(ft)
          if not lang then return end

          -- Fails harmlessly when the parser for this filetype isn't installed.
          if not pcall(vim.treesitter.start, event.buf, lang) then return end

          if not no_indent[ft] then
            vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      require("nvim-treesitter-textobjects").setup({
        select = { lookahead = true },   -- jump forward to the next one if not inside it
        move = { set_jumps = true },     -- record jumps so <C-o> comes back
      })

      local select = require("nvim-treesitter-textobjects.select")
      local move = require("nvim-treesitter-textobjects.move")
      local swap = require("nvim-treesitter-textobjects.swap")

      -- Select: use with any operator. cif changes a function body, daa deletes
      -- an argument, vac selects a whole class.
      local objects = {
        f = "@function", c = "@class", a = "@parameter",
        i = "@conditional", l = "@loop",
      }
      for key, obj in pairs(objects) do
        vim.keymap.set({ "x", "o" }, "a" .. key, function()
          select.select_textobject(obj .. ".outer", "textobjects")
        end, { desc = "Around " .. obj:sub(2) })
        vim.keymap.set({ "x", "o" }, "i" .. key, function()
          select.select_textobject(obj .. ".inner", "textobjects")
        end, { desc = "Inside " .. obj:sub(2) })
      end

      -- Move between functions and classes.
      vim.keymap.set({ "n", "x", "o" }, "]f", function()
        move.goto_next_start("@function.outer", "textobjects")
      end, { desc = "Next function" })
      vim.keymap.set({ "n", "x", "o" }, "[f", function()
        move.goto_previous_start("@function.outer", "textobjects")
      end, { desc = "Previous function" })
      vim.keymap.set({ "n", "x", "o" }, "]c", function()
        move.goto_next_start("@class.outer", "textobjects")
      end, { desc = "Next class" })
      vim.keymap.set({ "n", "x", "o" }, "[c", function()
        move.goto_previous_start("@class.outer", "textobjects")
      end, { desc = "Previous class" })

      -- Reorder arguments without retyping them.
      vim.keymap.set("n", "<leader>cx", function()
        swap.swap_next("@parameter.inner")
      end, { desc = "Swap parameter with next" })
      vim.keymap.set("n", "<leader>cX", function()
        swap.swap_previous("@parameter.inner")
      end, { desc = "Swap parameter with previous" })
    end,
  },
}
