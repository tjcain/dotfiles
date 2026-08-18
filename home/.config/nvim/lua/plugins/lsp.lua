-- Language servers.
--
-- Neovim 0.12 has a built-in LSP config system: vim.lsp.config() sets options
-- for a server, vim.lsp.enable() turns it on. nvim-lspconfig now just supplies
-- the sensible defaults (which command to run, how to find the project root),
-- and mason installs the actual server binaries so this works the same on
-- macOS, Linux and WSL without touching a system package manager.
return {
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      { "mason-org/mason.nvim", opts = { ui = { border = "rounded" } } },
      "mason-org/mason-lspconfig.nvim",
      "WhoIsSethDaniel/mason-tool-installer.nvim",
      { "j-hui/fidget.nvim", opts = {} },   -- shows LSP progress bottom-right
    },
    config = function()
      -- --- keymaps, attached per-buffer when a server connects --------------
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("tjc_lsp_attach", { clear = true }),
        callback = function(event)
          local function map(keys, fn, desc, mode)
            vim.keymap.set(mode or "n", keys, fn, { buffer = event.buf, desc = "LSP: " .. desc })
          end

          -- Telescope's pickers beat the built-in handlers for anything that
          -- can return more than one result.
          local tb = require("telescope.builtin")
          map("gd", tb.lsp_definitions, "Go to definition")
          map("gr", tb.lsp_references, "References")
          map("gI", tb.lsp_implementations, "Implementations")
          map("gy", tb.lsp_type_definitions, "Type definition")
          map("gD", vim.lsp.buf.declaration, "Go to declaration")
          map("K", vim.lsp.buf.hover, "Hover docs")
          map("gK", vim.lsp.buf.signature_help, "Signature help")
          map("<leader>cr", vim.lsp.buf.rename, "Rename symbol")
          map("<leader>ca", vim.lsp.buf.code_action, "Code action", { "n", "v" })

          local client = vim.lsp.get_client_by_id(event.data.client_id)

          -- Highlight other uses of the symbol under the cursor while it rests.
          if client and client:supports_method("textDocument/documentHighlight") then
            local hl_group = vim.api.nvim_create_augroup("tjc_lsp_highlight", { clear = false })
            vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
              buffer = event.buf, group = hl_group, callback = vim.lsp.buf.document_highlight,
            })
            vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
              buffer = event.buf, group = hl_group, callback = vim.lsp.buf.clear_references,
            })
          end

          -- Inlay hints (parameter names, inferred types), toggleable - they
          -- are excellent while learning a codebase and noise once you know it.
          if client and client:supports_method("textDocument/inlayHint") then
            map("<leader>uh", function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }), { bufnr = event.buf })
            end, "Toggle inlay hints")
          end
        end,
      })

      -- --- capabilities -----------------------------------------------------
      -- Tell every server what the completion engine can handle (snippets,
      -- additional text edits, and so on).
      local capabilities = vim.lsp.protocol.make_client_capabilities()
      local ok_blink, blink = pcall(require, "blink.cmp")
      if ok_blink then capabilities = blink.get_lsp_capabilities(capabilities) end
      vim.lsp.config("*", { capabilities = capabilities })

      -- --- per-server settings ---------------------------------------------
      vim.lsp.config("gopls", {
        settings = {
          gopls = {
            gofumpt = true,
            usePlaceholders = true,
            completeUnimported = true,
            staticcheck = true,
            analyses = {
              unusedparams = true,
              unusedwrite = true,
              nilness = true,
              shadow = true,
            },
            hints = {
              assignVariableTypes = true,
              compositeLiteralFields = true,
              constantValues = true,
              parameterNames = true,
              rangeVariableTypes = true,
            },
          },
        },
      })

      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            runtime = { version = "LuaJIT" },
            workspace = { checkThirdParty = false },
            -- Stop it warning about `vim` being undefined in this very config.
            diagnostics = { globals = { "vim" } },
            hint = { enable = true },
            format = { enable = false },   -- stylua does this
          },
        },
      })

      vim.lsp.config("vtsls", {
        settings = {
          typescript = {
            updateImportsOnFileMove = { enabled = "always" },
            inlayHints = {
              parameterNames = { enabled = "literals" },
              variableTypes = { enabled = false },
              functionLikeReturnTypes = { enabled = true },
            },
          },
        },
      })

      vim.lsp.config("basedpyright", {
        settings = {
          basedpyright = {
            analysis = {
              typeCheckingMode = "standard",   -- "strict" is exhausting on scratch code
              autoImportCompletions = true,
              diagnosticSeverityOverrides = { reportMissingImports = "warning" },
            },
          },
        },
      })

      -- ruff handles linting and formatting; let basedpyright do types only,
      -- otherwise you get every diagnostic reported twice.
      vim.lsp.config("ruff", {
        on_attach = function(client) client.server_capabilities.hoverProvider = false end,
      })

      vim.lsp.config("yamlls", {
        settings = { yaml = { keyOrdering = false } },
      })

      -- --- install and enable ----------------------------------------------
      require("mason-lspconfig").setup({
        ensure_installed = {
          "gopls",
          "vtsls",          -- typescript / javascript
          "basedpyright",   -- python types
          "ruff",           -- python lint + format
          "lua_ls",
          "marksman",       -- markdown
          "jsonls",
          "yamlls",
          "bashls",
          "taplo",          -- toml
        },
        -- mason-lspconfig calls vim.lsp.enable() for each installed server,
        -- picking up the vim.lsp.config() settings above.
        automatic_enable = true,
      })

      -- Formatters and linters aren't language servers, so mason-lspconfig
      -- doesn't manage them. This does.
      require("mason-tool-installer").setup({
        ensure_installed = {
          "gofumpt", "goimports", "delve",
          "prettierd",
          "stylua",
          "shfmt",
        },
        run_on_start = true,
      })

      -- Dart's LSP ships with the Flutter SDK rather than mason - flutter-tools
      -- (see lang.lua) configures and starts it.
    end,
  },
}
