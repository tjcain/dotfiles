-- Formatting on save, via conform.nvim.
--
-- Format-on-save is the right default, but it's toggleable: :FormatToggle when
-- you're in someone else's badly formatted repo and don't want a 400-line diff.
return {
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      { "<leader>cf", function() require("conform").format({ async = true, lsp_format = "fallback" }) end,
        mode = { "n", "v" }, desc = "Format buffer" },
    },
    opts = {
      formatters_by_ft = {
        go = { "goimports", "gofumpt" },   -- imports first, then formatting
        lua = { "stylua" },
        python = { "ruff_fix", "ruff_format" },
        javascript = { "prettierd", "prettier", stop_after_first = true },
        typescript = { "prettierd", "prettier", stop_after_first = true },
        typescriptreact = { "prettierd", "prettier", stop_after_first = true },
        json = { "prettierd", "prettier", stop_after_first = true },
        jsonc = { "prettierd", "prettier", stop_after_first = true },
        yaml = { "prettierd", "prettier", stop_after_first = true },
        markdown = { "prettierd", "prettier", stop_after_first = true },
        html = { "prettierd", "prettier", stop_after_first = true },
        css = { "prettierd", "prettier", stop_after_first = true },
        sh = { "shfmt" },
        bash = { "shfmt" },
        -- dart is formatted by its LSP (see lsp_format below)
      },
      format_on_save = function(bufnr)
        if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then return end
        return { timeout_ms = 1000, lsp_format = "fallback" }
      end,
      formatters = {
        shfmt = { prepend_args = { "-i", "2", "-ci" } },
      },
    },
    init = function()
      -- Make gq use conform too.
      vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"

      vim.api.nvim_create_user_command("FormatToggle", function(args)
        if args.bang then
          vim.b.disable_autoformat = not vim.b.disable_autoformat   -- this buffer only
        else
          vim.g.disable_autoformat = not vim.g.disable_autoformat
        end
        local scope = args.bang and "buffer" or "global"
        local state = (args.bang and vim.b.disable_autoformat or vim.g.disable_autoformat) and "off" or "on"
        vim.notify(("format-on-save %s (%s)"):format(state, scope))
      end, { bang = true, desc = "Toggle format on save (! for buffer only)" })
    end,
  },
}
