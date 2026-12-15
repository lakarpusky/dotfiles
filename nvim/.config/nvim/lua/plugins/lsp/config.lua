-- nvim-lspconfig: server configs for vim.lsp.config/enable, plus diagnostics setup
-- @see https://github.com/neovim/nvim-lspconfig
return {
  "neovim/nvim-lspconfig",
  event = { "BufReadPre", "BufNewFile" },
  dependencies = { "saghen/blink.cmp" },
  config = function()
    local blink, lsp_utils = require("blink.cmp"), require("utils.lsp")
    local icons = require("utils.icons").diagnostics

    vim.lsp.log.set_level("ERROR")
    vim.diagnostic.config({
      -- Message only on the cursor line; full list via <leader>xx, lines via <leader>uv
      virtual_text = lsp_utils.virtual_text,
      virtual_lines = false,
      signs = {
        text = {
          [vim.diagnostic.severity.ERROR] = icons.ERROR,
          [vim.diagnostic.severity.WARN] = icons.WARN,
          [vim.diagnostic.severity.HINT] = icons.HINT,
          [vim.diagnostic.severity.INFO] = icons.INFO,
        },
      },
      severity_sort = true,
      update_in_insert = false,
      underline = true,
      float = {
        source = "if_many",
        header = "",
        prefix = "",
        focusable = false,
        format = function(diagnostic)
          return string.format(" %s ", diagnostic.message)
        end,
        max_width = 80,
        wrap = true,
      },
    })

    vim.api.nvim_create_user_command("LspInfo", "checkhealth vim.lsp", { desc = "LSP health" })

    local capabilities = blink.get_lsp_capabilities()
    -- Only resolve documentation/details when an item is selected, not for the entire list
    capabilities.textDocument.completion.completionItem.snippetSupport = true
    capabilities.textDocument.completion.completionItem.resolveSupport = {
      properties = { "documentation", "detail", "additionalTextEdits" },
    }

    vim.lsp.config("*", {
      capabilities = capabilities,
      on_attach = lsp_utils.on_attach,
      -- Performance: Wait 200ms after typing stops before sending changes to LSP
      flags = { debounce_text_changes = 200 },
    })

    -- Emmet only where markup is written by hand (no abbreviation items in TSX/JSX)
    vim.lsp.config("emmet_ls", {
      filetypes = { "html", "css", "scss", "less" },
    })

    -- Harper (spelling + grammar) only on prose; its defaults also lint code comments
    vim.lsp.config("harper_ls", {
      filetypes = { "markdown", "text", "gitcommit" },
    })

    vim.lsp.enable({
      "cssls",
      "eslint",
      "html",
      "emmet_ls",
      "jsonls",
      "lua_ls",
      "yamlls",
      "pyright",
      "marksman",
      "harper_ls",
      "tombi",
      "bashls",
    })
  end,
}
