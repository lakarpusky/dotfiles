-- mason.nvim: installs LSP servers, formatters, linters and debug adapters
-- @see https://github.com/mason-org/mason.nvim
return {
  "mason-org/mason.nvim",
  dependencies = { "WhoIsSethDaniel/mason-tool-installer.nvim" },
  tag = "v2.2.1",
  config = function()
    local mason = require("mason")
    local mason_tool_installer = require("mason-tool-installer")
    mason.setup({ ui = { icons = require("utils.icons").mason } })
    -- Single source of truth for all Mason-managed tools
    -- LSP servers + formatters + linters + debug adapters
    mason_tool_installer.setup({
      ensure_installed = {
        "html-lsp",
        "css-lsp",
        "lua-language-server",
        "emmet-ls",
        "json-lsp",
        "yaml-language-server",
        "marksman",
        "harper-ls",
        "tombi",
        "bash-language-server",
        -- Formatters
        "prettierd",
        "stylua",
        "mdformat",
        "shfmt",
        -- Linters
        "eslint-lsp",
        "shellcheck", -- used by bash-language-server for diagnostics
        -- Debug adapters
        "js-debug-adapter",
        -- python specific
        "pyright",
        "ruff",
        "debugpy",
      },
      auto_update = false, -- update on purpose with :MasonToolsUpdate
      run_on_start = true, -- still installs anything missing
    })
  end,
}
