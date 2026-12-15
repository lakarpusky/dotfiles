local M = {}

-- Diagnostic virtual text: cursor line only (used by lsp/config.lua and the <leader>uv toggle)
M.virtual_text = { current_line = true, spacing = 4, source = "if_many", prefix = "●" }

-- Inlay hints start on only for these filetypes (toggle: <leader>uh)
local inlay_hint_fts = { typescript = true, typescriptreact = true, lua = true }

M.on_attach = function(client, bufnr)
  -- CRITICAL: Disable LSP formatting in favor of conform.nvim (faster, more consistent)
  client.server_capabilities.documentFormattingProvider = false
  client.server_capabilities.documentRangeFormattingProvider = false

  -- Performance: Disable semantic tokens, treesitter provides better syntax highlighting
  client.server_capabilities.semanticTokensProvider = nil

  -- Inlay hints: scoped to this buffer only (filter key is `bufnr`)
  if client:supports_method("textDocument/inlayHint") then
    vim.lsp.inlay_hint.enable(inlay_hint_fts[vim.bo[bufnr].filetype] == true, { bufnr = bufnr })
  end

  -- Code lens: off by default, follows the global toggle (<leader>ul)
  if vim.g.codelens_enabled and client:supports_method("textDocument/codeLens") then
    vim.lsp.codelens.enable(true, { bufnr = bufnr })
  end

  -- Border comes from 'winborder'
  vim.keymap.set("n", "K", function()
    vim.lsp.buf.hover({ max_width = 80, max_height = 30 })
  end, { buffer = bufnr, desc = "Hover Documentation" })

  vim.keymap.set("n", "<M-LeftMouse>", function()
    Snacks.picker.lsp_definitions()
  end, { buffer = bufnr, desc = "Go to Definition" })
end

-- Code lens toggle state, applied to all attached buffers
M.set_codelens = function(enabled)
  vim.g.codelens_enabled = enabled
  vim.lsp.codelens.enable(enabled)
end

return M
