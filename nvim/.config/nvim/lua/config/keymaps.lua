-- Global keymaps. Plugin keys live in each plugin spec (`keys = {}`).
--
-- Leader layout (one meaning per prefix):
--   <space> smart picker   f find      g git        h hunks     l LSP
--   x lists                t tests     d debug      u toggles
--   o terminals            c change    s replace    e explorer
--   <tab> tabs             n package.json only      m markdown only   j jest files only

local map = function(mode, lhs, rhs, opts)
  vim.keymap.set(mode, lhs, rhs, vim.tbl_extend("force", { silent = true }, opts or {}))
end

-- File explorer (neo-tree)
map("n", "<leader>ee", "<Cmd>Neotree toggle<CR>", { desc = "Toggle explorer" })
map("n", "<leader>ef", "<Cmd>Neotree reveal<CR>", { desc = "Reveal file" })
map("n", "<leader>er", "<Cmd>Neotree refresh<CR>", { desc = "Refresh explorer" })

-- Windows: <C-h/j/k/l> to move, splits via built-in <C-w>v / <C-w>s / <C-w>c
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- Tabs (next/prev: built-in gt / gT)
map("n", "<leader><tab>n", "<cmd>tabnew<CR>", { desc = "New tab" })
map("n", "<leader><tab>x", "<cmd>tabclose<CR>", { desc = "Close tab" })

-- Selection and movement
map("n", "<S-Down>", "Vj", { desc = "Start line selection down" })
map("n", "<S-Up>", "Vk", { desc = "Start line selection up" })
map("n", "<M-BS>", "db", { desc = "Delete word backward" })
map("n", "<M-Down>", ":m +1<CR>==", { desc = "Move line down" })
map("n", "<M-Up>", ":m -2<CR>==", { desc = "Move line up" })
map("i", "<S-Down>", "<Esc>Vj", { desc = "Start line selection down" })
map("i", "<S-Up>", "<Esc>Vk", { desc = "Start line selection up" })
map("i", "<M-BS>", "<C-w>", { desc = "Delete word backward" })
map("i", "<M-Down>", "<Esc>:m .+1<CR>==gi", { desc = "Move line down" })
map("i", "<M-Up>", "<Esc>:m .-2<CR>==gi", { desc = "Move line up" })
map("v", "<S-Down>", "j", { desc = "Extend selection down" })
map("v", "<S-Up>", "k", { desc = "Extend selection up" })
map("v", "<M-Up>", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })
map("v", "<M-Down>", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "I", "<Esc>i", { desc = "Cancel selection and insert" })

-- Change / clear
map("n", "<leader>ch", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
map("n", "<leader>cn", "cgn", { desc = "Change next occurrence" })

-- Managers
map("n", "<leader>L", "<cmd>Lazy<CR>", { desc = "Lazy" })
map("n", "<leader>M", "<cmd>Mason<CR>", { desc = "Mason" })

-- LSP
map("n", "<leader>lr", vim.lsp.buf.rename, { desc = "Rename symbol" })
map({ "n", "x" }, "<leader>la", vim.lsp.buf.code_action, { desc = "Code action" })
map({ "n", "x" }, "<leader>lf", function()
  require("conform").format({ async = true, lsp_format = "never" })
end, { desc = "Format" })
map("n", "<leader>ld", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "<leader>li", "<cmd>LspInfo<CR>", { desc = "LSP info" })
map("n", "<leader>lR", "<cmd>LspRestart<CR>", { desc = "LSP restart" })

-- Terminals (Snacks)
map({ "n", "t" }, "<C-t>", function()
  Snacks.terminal.toggle()
end, { desc = "Toggle terminal" })
map("n", "<leader>oh", function()
  Snacks.terminal(nil, { win = { position = "bottom", height = 0.3 } })
end, { desc = "Terminal below" })
map("n", "<leader>ov", function()
  Snacks.terminal(nil, { win = { position = "right", width = 0.3, height = 1.0 }, id = "claude_term" })
end, { desc = "Terminal right" })

-- Buffers
map("n", "<leader>bd", "<cmd>bdelete<CR>", { desc = "Delete buffer" })
map("n", "<leader>ba", "<cmd>%bd|e#<CR>", { desc = "Delete other buffers" })
map("n", "<Tab>", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<S-Tab>", "<cmd>bprevious<CR>", { desc = "Previous buffer" })

-- Editing
-- Saves are silent: a failed write still shows its error (:h :silent)
map("n", "<C-s>", "<cmd>silent write<CR>", { desc = "Save file" })
map("i", "<C-s>", "<Esc><cmd>silent write<CR>a", { desc = "Save file" })
-- A bare `:w` becomes `:silent w`; :wq, :w {file} and the like are untouched
map("ca", "w", function()
  return (vim.fn.getcmdtype() == ":" and vim.fn.getcmdline() == "w") and "silent w" or "w"
end, { expr = true, desc = "Silent :w" })
map("x", "<leader>p", '"_dP', { desc = "Paste without yanking" })
map("n", "<M-a>", "ggVG", { desc = "Select all" })

-- Git buffer actions (hunks: <leader>h*, ]h / [h)
map("n", "<leader>gS", "<cmd>Gitsigns stage_buffer<CR>", { desc = "Stage buffer" })
map("n", "<leader>gR", "<cmd>Gitsigns reset_buffer<CR>", { desc = "Reset buffer" })
map("n", "<leader>gd", "<cmd>Gitsigns diffthis<CR>", { desc = "Diff against index" })
map("n", "<leader>gD", function()
  require("gitsigns").diffthis("~")
end, { desc = "Diff against last commit" })
