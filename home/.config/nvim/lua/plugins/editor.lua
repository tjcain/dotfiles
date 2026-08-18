return {
  -- Edit the filesystem like a buffer: rename with cw, delete with dd, create
  -- by typing a new line, then :w to apply. Far better than a tree sidebar.
  {
    "stevearc/oil.nvim",
    lazy = false,   -- must be loaded to handle `nvim <dir>`
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      default_file_explorer = true,
      view_options = { show_hidden = true },
      keymaps = { ["<C-h>"] = false, ["<C-l>"] = false },   -- keep window nav
    },
    keys = {
      { "-", "<cmd>Oil<cr>", desc = "Open parent directory" },
      { "<leader>fe", "<cmd>Oil<cr>", desc = "File explorer" },
    },
  },

  -- mini.nvim: several small, well-made modules rather than several plugins.
  {
    "echasnovski/mini.nvim",
    event = "VeryLazy",
    config = function()
      -- Better a/i text objects: ci( works from anywhere on the line, and you
      -- get things like `af` for function call, `aa` for argument.
      require("mini.ai").setup({ n_lines = 500 })

      -- Add, delete and replace surroundings. Mapped under `gs` rather than
      -- the default `s`, because flash.nvim (below) owns `s` for jumping.
      --   gsa  add     (gsaiw" wraps a word in quotes)
      --   gsd  delete  (gsd" removes them)
      --   gsr  replace (gsr"' turns "x" into 'x')
      require("mini.surround").setup({
        mappings = {
          add = "gsa", delete = "gsd", find = "gsf", find_left = "gsF",
          highlight = "gsh", replace = "gsr", update_n_lines = "gsn",
        },
      })

      -- Auto-close brackets and quotes, treesitter-aware.
      require("mini.pairs").setup()

      -- No mini.comment: Neovim 0.10+ has gc/gcc built in.
    end,
  },

  -- Jump anywhere on screen with two characters. Once this is muscle memory,
  -- it replaces most searching-to-navigate.
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash jump" },
      { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash treesitter" },
    },
  },

  -- Detect the indentation an existing file actually uses, instead of forcing
  -- yours onto it. Essential when working across other people's repos.
  { "tpope/vim-sleuth", event = { "BufReadPre", "BufNewFile" } },

  -- Undo history as a tree. The single best "I've broken everything" escape.
  {
    "mbbill/undotree",
    cmd = "UndotreeToggle",
    keys = { { "<leader>U", "<cmd>UndotreeToggle<cr>", desc = "Undo tree" } },
  },
}
