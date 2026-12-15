-- Leader Key (set before lazy.vim loads)
vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.editorconfig = true -- a repo's .editorconfig wins over the defaults below

-- vim.cmd("let g:netrw_liststyle = 3")
-- vim.o for plain values (typed per option, like :set); vim.opt only for tables/lists and :append
local o, opt = vim.o, vim.opt

-- Performance & Behavior
o.swapfile = false
o.backup = false -- no backup files
o.writebackup = false -- no backup before overwriting
o.undofile = true -- persistent undo
o.undodir = vim.fn.stdpath("data") .. "/undo" -- undo directory
o.updatetime = 250 -- faster update time
o.timeoutlen = 300 -- faster key sequence timeout
o.redrawtime = 1500 -- max time for syntax highlighting
o.lazyredraw = false -- don't set true, causes issues with modern nvim

-- Buffer & Window Behavior
-- switchbuf: When switching buffers, prefer: last window -> existing tab -> already open window
o.switchbuf = "uselast,usetab,useopen"
o.confirm = true -- confirm before closing unsaved

-- Line display
o.number = true
o.relativenumber = true
o.numberwidth = 4
o.cursorline = true
-- Performance: Only highlight line number, not entire line (reduces visual noise and improves performance)
o.cursorlineopt = "number"
-- Always show signcolumn (width=1) to prevent text shifting when diagnostics appear
o.signcolumn = "yes:1"
o.showmode = false -- don't display mode
o.showcmd = false -- don't show command in last line
o.ruler = false -- don't show cursor position (statusline handles this)
o.laststatus = 3 -- one global statusline (required by edgy.nvim; lualine used to set it)
opt.shortmess:append("S") -- search count lives in the statusline
opt.shortmess:append("I") -- no intro screen: it flashed before the startup picker
opt.shortmess:append("W") -- no "written" for writes that aren't silenced (e.g. :w {file})
opt.shortmess:append("u") -- no undo/redo messages ("1 line less; before #12 ...")

-- Scrolling
o.scrolloff = 8 -- Lines of context
o.sidescrolloff = 8 -- Columns of context
o.smoothscroll = true -- smooth scrolling (nvim 0.10+)

-- Text wrapping
o.wrap = true -- display wrapping
o.linebreak = true -- break at words for display
o.textwidth = 0 -- no automatic line breaks
o.breakindent = true -- wrapped lines continue visually indented

-- Folding: treesitter folds, all open by default; the statuscolumn marks closed ones
o.foldmethod = "expr"
o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
o.foldlevel = 99
o.foldminlines = 1 -- a fold must span more than 1 screen line to be shown closed
o.foldenable = true
o.fillchars = [[eob: ,fold: ,foldopen:,foldsep: ,foldclose:]]

-- Visual indicators
o.list = true -- show whitespace characters
o.listchars = "tab: ,trail:·,nbsp:%,extends:▶,precedes:◀"

-- Colors
o.termguicolors = true
o.background = "dark" -- colorschemes that can be light or dark will be made dark
o.title = true -- Allows neovim to send the Terminal details of the current window, instead of just getting 'v'

-- Indentation
o.tabstop = 2 -- 2 spaces for tabs (also prettier default)
o.shiftwidth = 2 -- 2 spaces for indent width
o.expandtab = true -- expand tab to spaces
o.smartindent = true -- smart auto-indenting

-- System integration
opt.clipboard:append("unnamedplus") -- use system clipboard as default register
o.mouse = "a" -- enable mouse support

-- Search
o.ignorecase = true -- ignore case when searching
o.smartcase = true -- if search include mixed case, assumes we want case-sensitive

-- Better grep
o.grepprg = "rg --hidden --vimgrep --smart-case --glob=!.git"
o.grepformat = "%f:%l:%c:%m" -- grep output format

-- Splits
o.splitright = true -- split vertical window to the right
o.splitbelow = true -- split horizontal window to the bottom
-- Keep the text on the same screen line when opening splits (nvim 0.9+)
o.splitkeep = "screen"

-- Completion & Command Line
-- Fuzzy command-line completion: e.g. `:e fi` matches `file.txt`
o.wildoptions = "fuzzy,pum" -- fuzzy matching + popup menu
o.completeopt = "menu,menuone,noselect" -- show menu even for single match, don't auto-select
o.pumheight = 15 -- max height for completion popup
o.cmdheight = 0 -- hide command line when not in use (needs ui2 below to avoid "Press ENTER")

opt.messagesopt:append("timeout:10000") -- ui2: messages stay in the popup for 10 s

-- Nvim 0.12 message/cmdline UI (experimental). Without it, cmdheight=0 still shows hit-enter prompts.
local ok_ui2, ui2 = pcall(require, "vim._core.ui2")
if ok_ui2 then
  ui2.enable({
    enable = true,
    msg = {
      -- Messages go to a temporary popup (repeats show a count; each one fades after
      -- 'messagesopt' timeout, set to 10 s above). Warnings ("wmsg") stay in the cmdline row:
      -- that keeps "search hit BOTTOM, continuing at TOP", which can't be targeted on its own.
      -- "recording @q" is mode text, not a message, so targets don't affect it.
      targets = { default = "msg", wmsg = "cmd" },
    },
  })
end

-- One border style for every floating window (plugins use the same "rounded")
o.winborder = "rounded"

-- Special modes
o.virtualedit = "block" -- visual block beyond line end
o.inccommand = "split" -- live preview of substitutions

-- Cursor shape: steady block in normal/visual; only the insert cursor blinks
o.guicursor = "n-v-c-sm:block-nCursor," .. "i-ci-ve:ver25-Cursor-blinkon100-blinkoff100," .. "r-cr-o:hor20"
