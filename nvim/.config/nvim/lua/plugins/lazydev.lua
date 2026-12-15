-- lazydev.nvim: vim.* API completion for Lua config files
-- @see https://github.com/folke/lazydev.nvim
return {
  "folke/lazydev.nvim",
  ft = "lua",
  opts = {
    library = {
      { path = "${3rd}/luv/library", words = { "vim%.uv" } },
    },
  },
}
