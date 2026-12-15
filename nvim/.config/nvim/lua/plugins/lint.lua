-- nvim-lint: linters the LSPs don't cover, stylelint (CSS) and ruff (Python)
-- @see https://github.com/mfussenegger/nvim-lint
return {
  "mfussenegger/nvim-lint",
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    -- One diagnostics source per language: JSON/YAML/Lua are covered by their LSPs
    require("lint").linters_by_ft = {
      css = { "stylelint" },
      scss = { "stylelint" },
      less = { "stylelint" },
      python = { "ruff" },
    }

    -- Debounced linting for performance
    require("utils.autocmd")("Lint", { "BufEnter", "BufWritePost", "InsertLeave" }, function()
      vim.defer_fn(function()
        require("lint").try_lint()
      end, 200)
    end)
  end,
}
