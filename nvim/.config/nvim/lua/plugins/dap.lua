-- nvim-dap: debugger for JS/TS (Mason's js-debug server) and Python (debugpy)
-- @see https://github.com/mfussenegger/nvim-dap
return {
  "mfussenegger/nvim-dap",
  dependencies = {
    "rcarriga/nvim-dap-ui", -- UI for sessions, scopes, breakpoints
    "nvim-neotest/nvim-nio", -- Async lib for UI
    "theHamsta/nvim-dap-virtual-text", -- Inline variable previews (like VSCode)
  },
  keys = {
    -- stylua: ignore start
    { "<F5>", function() require("dap").continue() end, desc = "Debug: Start/Continue" },
    { "<F10>", function() require("dap").step_over() end, desc = "Debug: Step Over" },
    { "<F11>", function() require("dap").step_into() end, desc = "Debug: Step Into" },
    { "<F12>", function() require("dap").step_out() end, desc = "Debug: Step Out" },
    { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle Breakpoint" },
    { "<leader>dB", function() require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: ")) end, desc = "Conditional Breakpoint" },
    { "<leader>dc", function() require("dap").run_to_cursor() end, desc = "Run to Cursor" },
    { "<leader>dl", function() require("dap").run_last() end, desc = "Run Last" },
    { "<leader>dr", function() require("dap").repl.toggle() end, desc = "Toggle REPL" },
    { "<leader>du", function() require("dapui").toggle() end, desc = "Toggle UI" },
    -- stylua: ignore end
  },
  config = function()
    local dap, dapui, dap_vt = require("dap"), require("dapui"), require("nvim-dap-virtual-text")

    -- Setup UI and virtual text
    local icons = require("utils.icons").dap
    -- dap-ui merges this with its defaults; the type annotation just lists every field as required
    ---@diagnostic disable-next-line: missing-fields
    dapui.setup({ controls = { icons = vim.tbl_map(vim.trim, icons.controls) } }) -- default layout: scopes, stacks, watches
    dap_vt.setup({ commented = true }) -- Show values as comments for non-intrusive view

    -- Auto-open/close UI on sessions (integrates with dropbar/breadcrumbs)
    -- stylua: ignore start
    dap.listeners.before.attach.dapui_config = function() dapui.open() end
    dap.listeners.before.launch.dapui_config = function() dapui.open() end
    dap.listeners.before.event_terminated.dapui_config = function() dapui.close() end
    dap.listeners.before.event_exited.dapui_config = function() dapui.close() end
    -- stylua: ignore end

    dap.adapters.python = {
      type = "executable",
      command = vim.fn.stdpath("data") .. "/mason/packages/debugpy/venv/bin/python",
      args = { "-m", "debugpy.adapter" },
    }

    dap.configurations.python = {
      {
        type = "python",
        request = "launch",
        name = "Launch file",
        program = "${file}",
        pythonPath = function()
          local venv = os.getenv("VIRTUAL_ENV")
          return venv and (venv .. "/bin/python") or "python3"
        end,
      },
    }

    -- JS/TS adapters: Mason's js-debug-adapter ships js-debug/src/dapDebugServer.js
    -- pwa-node for server code, pwa-chrome for the browser/React client
    local js_debug = vim.fn.stdpath("data") .. "/mason/packages/js-debug-adapter/js-debug/src/dapDebugServer.js"
    for _, adapter in ipairs({ "pwa-node", "pwa-chrome" }) do
      dap.adapters[adapter] = {
        type = "server",
        host = "localhost",
        port = "${port}",
        executable = { command = "node", args = { js_debug, "${port}" } },
      }
    end

    -- Configurations fro JS/TS/React
    local js_languages = { "javascript", "typescript", "javascriptreact", "typescriptreact" }
    for _, lang in ipairs(js_languages) do
      dap.configurations[lang] = {
        -- Client-side: Debug React/JSX in browser (Umi dev servers)
        {
          type = "pwa-chrome",
          request = "launch",
          name = "Launch Chrome for React",
          url = "http://localhost:8000", -- Default Umi dev port
          webRoot = "${workspaceFolder}/src",
          sourceMaps = true,
          skipFiles = {
            "**/node_modules/**",
            "node_modules/**",
            "**/@umijs/**",
            "**/umi/**",
            "**/umi-production/**",
          },
          sourceMapPathOverrides = {
            ["webpack:///./~/*"] = "${webRoot}/*", -- Umi/Webpack source map mapping
            ["webpack:///./*.less"] = "${webRoot}/*.less", -- Map Less Files
          },
        },
        -- Server-side: Debug Node processes (e.g., Dva effects or Umi server plugins)
        {
          type = "pwa-node",
          request = "launch",
          name = "Launch Node File (Dva/Umi)",
          program = "${file}",
          cwd = "${workspaceFolder}",
          runtimeExecutable = "node", -- Or "tsx" if using TS directly (npm i -g tsx)
          sourceMaps = true,
          console = "integratedTerminal", -- Output in a Neovim split
          skipFiles = { "<node_internals>/**", "node_modules/**" },
        },
        {
          type = "pwa-node",
          request = "attach",
          name = "Attach to Node Process (Dva Effects)",
          processId = require("dap.utils").pick_process,
          cwd = "${workspaceFolder}",
          sourceMaps = true,
          skipFiles = { "<node_modules>/**", "node_modules/**" },
        },
      }
    end

    -- Optional: Custom breakpoint sign (integrates with gitsigns/icons)
    -- Breakpoint signs from the shared icon set, colored by theme diagnostic groups
    local signs = {
      DapBreakpoint = { icons.signs.breakpoint, "DiagnosticError" },
      DapBreakpointCondition = { icons.signs.breakpoint_condition, "DiagnosticWarn" },
      DapLogPoint = { icons.signs.log_point, "DiagnosticInfo" },
      DapStopped = { icons.signs.stopped, "DiagnosticOk", "CursorLine" },
      DapBreakpointRejected = { icons.signs.breakpoint_rejected, "DiagnosticHint" },
    }
    for name, sign in pairs(signs) do
      vim.fn.sign_define(name, { text = sign[1], texthl = sign[2], linehl = sign[3] or "", numhl = "" })
    end
  end,
}
