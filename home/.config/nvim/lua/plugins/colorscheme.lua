-- Rose Pine Moon, matching the tmux status line and WezTerm.
return {
  {
    "rose-pine/neovim",
    name = "rose-pine",
    lazy = false,
    priority = 1000,   -- must load before anything that reads highlight groups
    opts = {
      variant = "moon",
      dark_variant = "moon",
      styles = {
        italic = false,        -- italics render badly in a lot of terminals
        transparency = true,   -- let the terminal background show through
      },
      highlight_groups = {
        -- Make the two things you look at most stand out a little more.
        CursorLine = { bg = "overlay" },
        Search = { bg = "gold", fg = "base", inherit = false },
        IncSearch = { bg = "rose", fg = "base", inherit = false },
      },
    },
    config = function(_, opts)
      require("rose-pine").setup(opts)
      vim.cmd.colorscheme("rose-pine")
    end,
  },
}
