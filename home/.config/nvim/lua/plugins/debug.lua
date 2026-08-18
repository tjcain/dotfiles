-- Debugging. Worth the setup cost: stepping through code beats scattering
-- print statements, and being able to do it live is a real interview signal.
return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      -- The UI: scopes, breakpoints, call stack, watches and a repl.
      { "rcarriga/nvim-dap-ui", dependencies = { "nvim-neotest/nvim-nio" } },
      -- Show variable values inline next to the code as you step.
      { "theHamsta/nvim-dap-virtual-text", opts = {} },
      -- Language adapters that need more than a plain config.
      { "leoluz/nvim-dap-go", ft = "go", opts = {} },
      { "mfussenegger/nvim-dap-python", ft = "python" },
    },
    keys = {
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
      { "<leader>dB", function() require("dap").set_breakpoint(vim.fn.input("Condition: ")) end, desc = "Conditional breakpoint" },
      { "<leader>dc", function() require("dap").continue() end, desc = "Continue / start" },
      { "<leader>di", function() require("dap").step_into() end, desc = "Step into" },
      { "<leader>do", function() require("dap").step_over() end, desc = "Step over" },
      { "<leader>dO", function() require("dap").step_out() end, desc = "Step out" },
      { "<leader>dr", function() require("dap").repl.toggle() end, desc = "Toggle repl" },
      { "<leader>dl", function() require("dap").run_last() end, desc = "Run last" },
      { "<leader>dt", function() require("dap").terminate() end, desc = "Terminate" },
      { "<leader>du", function() require("dapui").toggle() end, desc = "Toggle debug UI" },
      { "<leader>de", function() require("dapui").eval() end, mode = { "n", "v" }, desc = "Evaluate expression" },
    },
    config = function()
      local dap, dapui = require("dap"), require("dapui")
      dapui.setup()

      -- Open the UI automatically when a session starts, close it when it ends.
      dap.listeners.after.event_initialized["dapui"] = function() dapui.open() end
      dap.listeners.before.event_terminated["dapui"] = function() dapui.close() end
      dap.listeners.before.event_exited["dapui"] = function() dapui.close() end

      vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
      vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
      vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticInfo", linehl = "Visual" })

      -- Python: use whichever interpreter the project's venv provides.
      local ok, dap_python = pcall(require, "dap-python")
      if ok then
        local venv = vim.fn.getcwd() .. "/.venv/bin/python"
        dap_python.setup(vim.fn.executable(venv) == 1 and venv or "python3")
      end
    end,
  },
}
