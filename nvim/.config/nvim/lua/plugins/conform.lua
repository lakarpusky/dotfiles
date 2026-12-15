-- conform.nvim: formatting on save and <leader>lf (prettierd, stylua, ruff, mdformat, tombi, shfmt)
-- @see https://github.com/stevearc/conform.nvim
return {
  "stevearc/conform.nvim",
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    require("conform").setup({
      formatters_by_ft = {
        javascript = { "prettierd" },
        typescript = { "prettierd" },
        javascriptreact = { "prettierd" },
        typescriptreact = { "prettierd" },
        css = { "prettierd" },
        scss = { "prettierd" },
        less = { "prettierd" },
        html = { "prettierd" },
        json = { "prettierd" },
        jsonc = { "prettierd" },
        yaml = { "prettierd" },
        markdown = { "mdformat" },
        toml = { "tombi" },
        sh = { "shfmt" },
        bash = { "shfmt" },
        lua = { "stylua" },
        python = { "ruff_format" },
      },

      -- Prose wraps at 120 (same as textwidth for markdown/text in config/autocmds.lua)
      formatters = {
        mdformat = { prepend_args = { "--wrap", "120" } },
      },

      -- Format before the write (sync): one write per save, so a silent :w stays silent.
      -- (format_after_save writes a second time with an unsilenced `update`.)
      -- Never use LSP formatting; organize imports stays manual (<leader>lo)
      format_on_save = {
        lsp_format = "never",
        timeout_ms = 1000,
      },

      -- Default options for manual formatting (<leader>lf)
      default_format_opts = { timeout_ms = 1000, lsp_format = "never" },
    })
  end,
}
