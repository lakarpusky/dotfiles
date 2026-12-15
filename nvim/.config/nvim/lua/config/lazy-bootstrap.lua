-----------------------
-- Bootstrap lazy.vim
-----------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end

vim.opt.rtp:prepend(lazypath)

-- One table: setup() ignores its second argument when the first one has a `spec` key
require("lazy").setup({
  spec = {
    { import = "plugins.lsp" },
    { import = "plugins" },
  },
  checker = { enabled = true, notify = false },
  change_detection = { notify = false },
  git = { timeout = 300 }, -- from default (120) to 300 bc some clone timeout checks
  ui = {
    border = "rounded",
    icons = require("utils.icons").lazy,
  },
})
