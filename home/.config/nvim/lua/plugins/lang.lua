-- Language-specific plugins. Everything else is handled generically by
-- treesitter + LSP + conform.
return {
  -- Dart / Flutter. The Dart LSP ships inside the Flutter SDK rather than
  -- mason, so this plugin locates it and wires up hot reload, device selection
  -- and the widget outline.
  {
    "nvim-flutter/flutter-tools.nvim",
    ft = { "dart" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {
      -- Respect fvm: use the SDK this project is pinned to, not a global one.
      fvm = true,
      widget_guides = { enabled = true },
      closing_tags = { enabled = true, highlight = "Comment", prefix = "// " },
      dev_log = { enabled = true, open_cmd = "botright 15split" },
      lsp = {
        color = { enabled = true },   -- colour swatches next to Color(...)
        settings = {
          showTodos = true,
          completeFunctionCalls = true,
          renameFilesWithClasses = "prompt",
          updateImportsOnRename = true,
          lineLength = 100,
        },
      },
    },
    keys = {
      { "<leader>Fr", "<cmd>FlutterRun<cr>", desc = "Flutter run" },
      { "<leader>Fq", "<cmd>FlutterQuit<cr>", desc = "Flutter quit" },
      { "<leader>FR", "<cmd>FlutterRestart<cr>", desc = "Flutter hot restart" },
      { "<leader>Fd", "<cmd>FlutterDevices<cr>", desc = "Flutter devices" },
      { "<leader>Fe", "<cmd>FlutterEmulators<cr>", desc = "Flutter emulators" },
      { "<leader>Fo", "<cmd>FlutterOutlineToggle<cr>", desc = "Flutter widget outline" },
      { "<leader>Fl", "<cmd>FlutterLogToggle<cr>", desc = "Flutter log" },
    },
  },

  -- Render markdown in the buffer: real headings, tables, checkboxes and code
  -- blocks, while still being a plain text file you can edit normally.
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    opts = {
      heading = { sign = false },
      code = { sign = false, width = "block", left_pad = 1, right_pad = 1 },
      -- Show the raw text of whichever line the cursor is on, so editing a
      -- heading or table doesn't fight the rendering.
      anti_conceal = { enabled = true },
    },
    keys = {
      { "<leader>um", "<cmd>RenderMarkdown toggle<cr>", desc = "Toggle markdown rendering" },
    },
  },

  -- Go: struct tag manipulation, test generation and interface stubs. Small
  -- and focused - gopls does the heavy lifting.
  {
    "fatih/vim-go",
    ft = "go",
    build = ":GoUpdateBinaries",
    init = function()
      -- Turn off everything gopls, treesitter and conform already do, and keep
      -- only the code-generation commands.
      vim.g.go_gopls_enabled = false
      vim.g.go_code_completion_enabled = false
      vim.g.go_fmt_autosave = false
      vim.g.go_imports_autosave = false
      vim.g.go_mod_fmt_autosave = false
      vim.g.go_doc_keywordprg_enabled = false
      vim.g.go_def_mapping_enabled = false
      vim.g.go_highlight_diagnostic_errors = false
      vim.g.go_highlight_diagnostic_warnings = false
    end,
    keys = {
      { "<leader>cgt", "<cmd>GoAddTags<cr>", ft = "go", desc = "Add struct tags" },
      { "<leader>cgT", "<cmd>GoRemoveTags<cr>", ft = "go", desc = "Remove struct tags" },
      { "<leader>cgi", "<cmd>GoImpl<cr>", ft = "go", desc = "Implement interface" },
      { "<leader>cge", "<cmd>GoIfErr<cr>", ft = "go", desc = "Insert if err != nil" },
      { "<leader>cgf", "<cmd>GoFillStruct<cr>", ft = "go", desc = "Fill struct" },
    },
  },
}
