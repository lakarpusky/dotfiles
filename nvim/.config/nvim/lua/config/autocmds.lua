local au = require("utils.autocmd")

-- Cursor line only in the active window, and not while typing
au("CursorLine", { "InsertLeave", "WinEnter" }, function()
  if vim.bo.buftype == "" then
    vim.wo.cursorline = true
  end
end)

au("CursorLine", { "InsertEnter", "WinLeave" }, function()
  vim.wo.cursorline = false
end)

-- Start screen: `nvim` with no file inside a git project opens the smart picker.
-- Outside a project (e.g. ~) it stays an empty buffer instead of scanning everything.
au("StartPicker", "StdinReadPre", function()
  vim.g.started_with_stdin = true
end)

au("StartPicker", "VimEnter", {
  once = true,
  callback = function()
    if vim.fn.argc() > 0 or vim.g.started_with_stdin then
      return
    end
    if vim.api.nvim_buf_get_name(0) ~= "" or vim.bo.filetype ~= "" then
      return
    end
    if not vim.fs.root(vim.fn.getcwd(), ".git") then
      return
    end
    vim.schedule(function()
      Snacks.picker.smart()
    end)
  end,
})

-- Reload files changed outside Neovim
vim.o.autoread = true
au("AutoReload", { "FocusGained", "BufEnter" }, function()
  if vim.fn.mode() ~= "c" and vim.fn.getcmdwintype() == "" then
    vim.cmd("checktime")
  end
end)

-- Terminals: no gutter, start in insert mode
au("Terminal", "TermOpen", function()
  vim.wo[0][0].number = false -- [0][0] = :setlocal for this window/buffer
  vim.wo[0][0].relativenumber = false
  vim.wo[0][0].signcolumn = "no"
  vim.cmd("startinsert")
end)

au("Terminal", { "BufEnter", "BufWinEnter" }, {
  pattern = "term://*",
  command = "startinsert",
})

-- Highlight yanked text (hl_op replaces the deprecated on_yank; fall back on older builds)
au("HighlightYank", "TextYankPost", function()
  (vim.hl.hl_op or vim.hl.on_yank)({ timeout = 200 })
end)

-- No comment leader on Enter/o and no comment auto-wrap
au("FormatOptions", "FileType", function()
  -- one flag per call: :remove() is typed to take a string
  local fo = vim.opt_local.formatoptions
  fo:remove("c")
  fo:remove("r")
  fo:remove("o")
end)

-- Reopen files at the last edit position
au("LastEditPosition", "BufReadPost", function()
  local mark, lcount = vim.api.nvim_buf_get_mark(0, '"'), vim.api.nvim_buf_line_count(0)
  if mark[1] > 0 and mark[1] <= lcount then
    pcall(vim.api.nvim_win_set_cursor, 0, mark)
  end
end)

-- No diagnostics inside node_modules (avoids LSP lag on dependency files)
au("NodeModules", { "BufRead", "BufNewFile" }, {
  pattern = "*/node_modules/*",
  callback = function(ev)
    vim.diagnostic.enable(false, { bufnr = ev.buf })
  end,
})

-- Prose files: Vim spell only for TeX (harper-ls checks markdown/text); text/markdown/json: no conceal
au("Prose", { "BufRead", "BufNewFile" }, {
  pattern = { "*.tex" },
  command = "setlocal spell",
})

au("Prose", { "BufRead", "BufNewFile" }, {
  pattern = { "*.txt", "*.md", "*.json" },
  command = "setlocal conceallevel=0",
})

-- Prose wraps at 120 while typing and with gq (mdformat reflows to 120 on save)
au("Prose", "FileType", {
  pattern = { "markdown", "text" },
  callback = function()
    vim.bo.textwidth = 120
  end,
})

-- Buffer-local keymaps for package.json and test files (lua/utils/filemaps.lua)
au("FileMaps", { "BufReadPost", "BufNewFile" }, {
  pattern = "package.json",
  callback = function(ev)
    require("utils.filemaps").package_json(ev.buf)
  end,
})

au("FileMaps", { "BufReadPost", "BufNewFile" }, {
  pattern = { "*test.js", "*test.ts", "*test.tsx", "*spec.ts", "*spec.tsx" },
  callback = function(ev)
    require("utils.filemaps").jest(ev.buf)
  end,
})
