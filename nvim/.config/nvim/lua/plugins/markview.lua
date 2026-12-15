-- markview.nvim: in-buffer markdown rendering, toggled with <leader>mp
-- @see https://github.com/OXY2DEV/markview.nvim
return {
  "OXY2DEV/markview.nvim",
  ft = { "markdown" },
  dependencies = { "nvim-treesitter/nvim-treesitter" },
  opts = {
    preview = {
      enable = false, -- don't render on attach; manual only
      icon_provider = "internal",
    },
  },
  keys = {
    { "<leader>mp", "<CMD>Markview Toggle<CR>", ft = "markdown", desc = "Markdown: toggle preview" },
  },
}
