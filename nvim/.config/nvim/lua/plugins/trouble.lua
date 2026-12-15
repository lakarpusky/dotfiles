-- trouble.nvim: diagnostics, quickfix and reference lists (<leader>x)
-- @see https://github.com/folke/trouble.nvim
return {
  "folke/trouble.nvim",
  event = "VeryLazy",
  cmd = "Trouble",
  opts = {
    auto_open = false,
    auto_close = true,
    icons = {
      indent = require("utils.icons").trouble.indent,
      kinds = require("utils.icons").trouble.kinds,
    },
  },
  keys = {
    { "<leader>xx", "<cmd>Trouble diagnostics toggle focus=true filter.buf=0<cr>", desc = "Buffer diagnostics" },
    { "<leader>xX", "<cmd>Trouble diagnostics toggle focus=true<cr>", desc = "Workspace diagnostics" },
    { "<leader>xq", "<cmd>Trouble quickfix toggle<CR>", desc = "Quickfix list" },
    { "<leader>xl", "<cmd>Trouble loclist toggle<CR>", desc = "Location list" },
    { "<leader>xr", "<cmd>Trouble lsp_references<cr>", desc = "LSP references" },
  },
}
