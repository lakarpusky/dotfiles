-- TypeScript/JavaScript: language server, TS-only helpers, package.json tooling
return {
  -- typescript-tools.nvim: TS/JS language server over tsserver, plus TS commands (<leader>l)
  -- @see https://github.com/pmizio/typescript-tools.nvim
  {
    "pmizio/typescript-tools.nvim",
    dependencies = { "nvim-lua/plenary.nvim", "neovim/nvim-lspconfig" },
    ft = { "typescript", "typescriptreact", "javascript", "javascriptreact" },
    opts = {
      on_attach = function(client, bufnr)
        -- Reuse shared on_attach for formatting/semantic tokens/inlay hints/codelens
        require("utils.lsp").on_attach(client, bufnr)
      end,
      settings = {
        separate_diagnostic_server = true,
        publish_diagnostic_on = "insert_leave",
        expose_as_code_action = "all",
        complete_function_calls = true,
        jsx_close_tag = { enable = false },
        tsserver_file_preferences = {
          -- Import style
          importModuleSpecifierPreference = "relative",
          includePackageJsonAutoImports = "on",
          -- Inlay hints
          includeInlayParameterNameHints = "all",
          includeInlayParameterNameHintsWhenArgumentMatchesName = false,
          includeInlayFunctionParameterTypeHints = true,
          includeInlayVariableTypeHints = false,
          includeInlayPropertyDeclarationTypeHints = true,
          includeInlayFunctionLikeReturnTypeHints = true,
          includeInlayEnumMemberValueHints = true,
          -- Completions
          includeCompletionsForModuleExports = true,
          includeCompletionsForImportStatements = true,
          includeCompletionsWithInsertText = true,
          includeCompletionsWithClassMemberSnippets = true,
          includeCompletionsWithObjectLiteralMethodSnippets = true,
          includeAutomaticOptionalChainCompletions = true,
          -- JS quote style
          quotePreference = "single",
        },
        -- Disable tsserver formatting (conform.nvim handles this)
        tsserver_format_options = {
          allowIncompleteCompletions = false,
          allowRenameOfImportPath = false,
        },
      },
    },
    keys = {
      -- stylua: ignore start
      { "<leader>lo", "<cmd>TSToolsOrganizeImports<CR>", ft = { "typescript", "typescriptreact", "javascript", "javascriptreact" }, desc = "Organize imports" },
      { "<leader>lu", "<cmd>TSToolsRemoveUnusedImports<CR>", ft = { "typescript", "typescriptreact", "javascript", "javascriptreact" }, desc = "Remove unused imports" },
      { "<leader>lm", "<cmd>TSToolsAddMissingImports<CR>", ft = { "typescript", "typescriptreact", "javascript", "javascriptreact" }, desc = "Add missing imports" },
      { "<leader>lS", "<cmd>TSToolsGoToSourceDefinition<CR>", ft = { "typescript", "typescriptreact", "javascript", "javascriptreact" }, desc = "Go to source definition" },
      { "<leader>lx", "<cmd>TSToolsFixAll<CR>", ft = { "typescript", "typescriptreact", "javascript", "javascriptreact" }, desc = "Fix all" },
      { "<leader>lF", "<cmd>TSToolsRenameFile<CR>", ft = { "typescript", "typescriptreact", "javascript", "javascriptreact" }, desc = "Rename file (update imports)" },
      -- stylua: ignore end
    },
  },

  -- template-string.nvim: turns quotes into backticks when typing ${} in JS/TS
  -- @see https://github.com/axelvc/template-string.nvim
  {
    "axelvc/template-string.nvim",
    event = "InsertEnter",
    ft = { "javascript", "typescript", "javascriptreact", "typescriptreact" },
    config = true,
  },

  -- ts-error-translator.nvim: plain-English TypeScript error messages
  -- @see https://github.com/dmmulroy/ts-error-translator.nvim
  -- opts = {} makes lazy.nvim call setup(); the plugin does nothing until then
  { "dmmulroy/ts-error-translator.nvim", ft = { "typescript", "typescriptreact" }, opts = {} },

  -- package-info.nvim: dependency versions and actions in package.json (<leader>n)
  -- @see https://github.com/vuki656/package-info.nvim
  {
    "vuki656/package-info.nvim",
    event = "BufEnter package.json",
    ft = "json",
    dependencies = "MunifTanjim/nui.nvim",
    opts = {
      icons = { enable = true, style = { outdated = "  ", up_to_date = "  " } },
      autostart = true, -- When `package.json` is opened
      hide_up_to_date = true,
      hide_unstable_versions = true,
      package_manager = "yarn",
    },
  },
}
