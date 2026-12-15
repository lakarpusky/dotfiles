-- Native global statusline (replaces lualine).
--   left:  [mode box: N I V VL VB S SL SB R C P SH T]  branch +a ~c -r
--   center: file icon + name *
--   right: diagnostics · selection (md/text: 3L 21W 142C, code: 3L; counts of 1 hidden; code files show total lines when not selecting) · [search] · REC @q · LSP language (TS, CSS...) · line:col
-- Segments only appear when they have something to say.
local M = {}

local icons = require("utils.icons")

-- Mode box: first char of nvim_get_mode().mode -> abbreviation and color slot
local modes = {
  n = { "N", "Normal" },
  i = { "I", "Insert" },
  v = { "V", "Visual" },
  V = { "VL", "Visual" },
  ["\22"] = { "VB", "Visual" },
  s = { "S", "Visual" },
  S = { "SL", "Visual" },
  ["\19"] = { "SB", "Visual" },
  R = { "R", "Replace" },
  c = { "C", "Command" },
  r = { "P", "Command" }, -- prompts: hit-enter, -- More --, :confirm
  ["!"] = { "SH", "Terminal" }, -- shell command running (:!cmd)
  t = { "T", "Terminal" },
}

-- Readable names for plugin/special buffers (the global statusline follows the focused window)
local labels = {
  snacks_picker_input = "Picker",
  snacks_picker_list = "Picker",
  snacks_terminal = "Terminal",
  trouble = "Trouble",
  qf = "Quickfix",
  lazy = "Lazy",
  mason = "Mason",
  ["grug-far"] = "Search & Replace",
  DiffviewFiles = "Diffview",
  DiffviewFileHistory = "Diffview",
  dapui_scopes = "Debug",
  ["neotest-summary"] = "Tests",
}

-- Special buffers that show no name at all (the window already says what it is)
local hidden = { ["neo-tree"] = true }

local function esc(s)
  return (s:gsub("%%", "%%%%"))
end

local function get_hl(name)
  return vim.api.nvim_get_hl(0, { name = name, link = false })
end

local function fg_of(...)
  for _, name in ipairs({ ... }) do
    local fg = get_hl(name).fg
    if fg then
      return fg
    end
  end
end

-- Mix two 0xRRGGBB colors: t = 0 gives a, t = 1 gives b
local function blend(a, b, t)
  local out = 0
  for shift = 16, 0, -8 do
    local ca, cb = bit.band(bit.rshift(a, shift), 0xff), bit.band(bit.rshift(b, shift), 0xff)
    out = out + bit.lshift(math.floor(ca + (cb - ca) * t + 0.5), shift)
  end
  return out
end

-- Cache of statusline-background variants of icon highlight groups (reset per theme)
local icon_hl = {} ---@type table<string, string>

-- Statusline groups take their colors from the theme, so any colorscheme works
function M.set_highlights()
  icon_hl = {}
  local base = get_hl("StatusLine")
  local function set(group, fg, extra)
    vim.api.nvim_set_hl(0, group, vim.tbl_extend("force", { fg = fg or base.fg, bg = base.bg }, extra or {}))
  end
  -- Mode box colors: vscode.nvim's own lualine theme (section "a"), reloaded so it follows
  -- 'background'; other colorschemes fall back to theme highlight groups
  package.loaded["lualine.themes.vscode"] = nil
  local ok, theme = pcall(require, "lualine.themes.vscode")
  local fallback = {
    Normal = "Function",
    Insert = "String",
    Visual = "Constant",
    Replace = "DiagnosticError",
    Command = "Special",
    Terminal = "String",
  }
  for slot, group in pairs(fallback) do
    local a = ok and theme[slot:lower()] and theme[slot:lower()].a
    local accent = a and a.bg or fg_of(group)
    vim.api.nvim_set_hl(0, "StlMode" .. slot, { fg = a and a.fg or base.bg, bg = accent, bold = true })
  end
  set("StlMuted", fg_of("Comment"))
  -- Branch: neutral gray between the bar's text and background, so the diff colors stand out
  set("StlBranch", (base.fg and base.bg) and blend(base.fg, base.bg, 0.4) or fg_of("LineNr"))
  -- line:col: lightly dimmed bar text (lighter than the branch)
  set("StlPos", (base.fg and base.bg) and blend(base.fg, base.bg, 0.25) or fg_of("LineNr"))
  -- Counts, one color each: lines blue, words like strings, chars like numbers, search like find matches
  set("StlLines", fg_of("Constant"))
  set("StlWords", fg_of("String"))
  set("StlChars", fg_of("Number"))
  set("StlSearch", fg_of("Function"))
  set("StlAdd", fg_of("Added", "GitSignsAdd", "DiffAdd"))
  set("StlChange", fg_of("Changed", "GitSignsChange", "DiffChange"))
  set("StlDelete", fg_of("Removed", "GitSignsDelete", "DiffDelete"))
  set("StlError", fg_of("DiagnosticError"))
  set("StlWarn", fg_of("DiagnosticWarn"))
  set("StlInfo", fg_of("DiagnosticInfo"))
  set("StlHint", fg_of("DiagnosticHint"))
end

-- Current mode's abbreviation and color slot; unknown modes show their raw name as Normal
local function current_mode()
  local m = vim.api.nvim_get_mode().mode
  return unpack(modes[m:sub(1, 1)] or { m:upper(), "Normal" })
end

local function mode()
  local abbr, slot = current_mode()
  return "%#StlMode" .. slot .. "# " .. abbr .. " "
end

-- Long branch names are cut in the middle so the centered file name keeps its place
local BRANCH_MAX = 24
local function short_branch(name)
  local n = vim.fn.strchars(name)
  if n <= BRANCH_MAX then
    return name
  end
  local head = math.ceil((BRANCH_MAX - 1) / 2)
  return vim.fn.strcharpart(name, 0, head) .. "…" .. vim.fn.strcharpart(name, n - (BRANCH_MAX - 1 - head))
end

local function git()
  local d = vim.b.gitsigns_status_dict
  if not d or not d.head or d.head == "" then
    return ""
  end
  local out = { "%#StlBranch#" .. icons.git_branch .. " " .. esc(short_branch(d.head)) }
  if (d.added or 0) > 0 then
    out[#out + 1] = "%#StlAdd#+" .. d.added
  end
  if (d.changed or 0) > 0 then
    out[#out + 1] = "%#StlChange#~" .. d.changed
  end
  if (d.removed or 0) > 0 then
    out[#out + 1] = "%#StlDelete#-" .. d.removed
  end
  return table.concat(out, " ")
end

-- Colored icons need the statusline background; derived groups are cached per theme
local function stl_group(hl)
  if not icon_hl[hl] then
    local name = "Stl" .. hl
    vim.api.nvim_set_hl(0, name, { fg = fg_of(hl), bg = get_hl("StatusLine").bg })
    icon_hl[hl] = name
  end
  return icon_hl[hl]
end

-- mini.icons glyph and its statusline group for the current file (nil for special buffers)
local function file_icon()
  local path = vim.api.nvim_buf_get_name(0)
  if vim.bo.buftype ~= "" or path == "" or not _G.MiniIcons then
    return
  end
  local glyph, hl = MiniIcons.get("file", vim.fn.fnamemodify(path, ":t"))
  return glyph, stl_group(hl)
end

---@param glyph? string file icon from file_icon()
---@param hl? string its statusline highlight group
local function file(glyph, hl)
  local name, icon = nil, ""
  local bt, ft = vim.bo.buftype, vim.bo.filetype
  if hidden[ft] then
    return ""
  end
  if bt == "help" then
    name = vim.fn.expand("%:t")
  elseif bt == "terminal" then
    name = "Terminal"
  elseif bt ~= "" then
    name = labels[ft] or labels[ft:lower()] or (ft ~= "" and ft or bt)
  else
    local path = vim.api.nvim_buf_get_name(0)
    name = path == "" and "[No Name]" or vim.fn.fnamemodify(path, ":t")
    if glyph then
      icon = "%#" .. hl .. "#" .. glyph .. " "
    end
  end
  local flags = ""
  if bt == "" and vim.bo.modified then
    flags = " *"
  elseif bt == "" and (vim.bo.readonly or not vim.bo.modifiable) then
    flags = " [RO]"
  end
  return icon .. "%#StatusLine#" .. esc(name) .. flags
end

local prose = { markdown = true, text = true }

local function selection()
  local m = vim.fn.mode()
  if m ~= "v" and m ~= "V" and m ~= "\22" then
    -- Not selecting: code files show their total line count in the same place
    if vim.bo.buftype == "" and not prose[vim.bo.filetype] then
      return "%#StlLines#" .. vim.api.nvim_buf_line_count(0) .. "L"
    end
    return ""
  end
  local counts = { { math.abs(vim.fn.line("v") - vim.fn.line(".")) + 1, "L", "StlLines" } }
  -- Prose also gets words and chars; code only needs the line count
  if prose[vim.bo.filetype] then
    -- visual_* keys only exist in Visual mode (:h wordcount())
    local wc = vim.fn.wordcount()
    counts[2] = { wc.visual_words or 0, "W", "StlWords" }
    counts[3] = { wc.visual_chars or 0, "C", "StlChars" }
  end
  local out = {}
  -- Only counts that say something: 1L, 1W and 1C are obvious from the selection itself
  for _, c in ipairs(counts) do
    if c[1] > 1 then
      out[#out + 1] = "%#" .. c[3] .. "#" .. c[1] .. c[2]
    end
  end
  return table.concat(out, " ")
end

local function search()
  if vim.v.hlsearch == 0 then
    return ""
  end
  local ok, s = pcall(vim.fn.searchcount, { maxcount = 999, timeout = 50 })
  if not ok or not s.total or s.total == 0 then
    return ""
  end
  return string.format("%%#StlSearch#[%d/%s]", s.current, s.incomplete == 2 and ">999" or s.total)
end

local function macro()
  local reg = vim.fn.reg_recording()
  return reg ~= "" and ("%#StlWarn#REC @" .. reg) or ""
end

local function diagnostics()
  local counts = vim.diagnostic.count(0)
  local signs = vim.diagnostic.config().signs
  local text = type(signs) == "table" and signs.text or {}
  local sev = vim.diagnostic.severity
  local out = {}
  for _, item in ipairs({
    { sev.ERROR, "StlError" },
    { sev.WARN, "StlWarn" },
    { sev.INFO, "StlInfo" },
    { sev.HINT, "StlHint" },
  }) do
    local n = counts[item[1]]
    if n and n > 0 then
      local icon = vim.trim(text[item[1]] or "●")
      out[#out + 1] = "%#" .. item[2] .. "#" .. icon .. " " .. n
    end
  end
  return table.concat(out, " ")
end

-- Language abbreviations where the filetype name isn't the usual one; others use FILETYPE
local lang_abbr = {
  typescript = "TS",
  typescriptreact = "TSX",
  javascript = "JS",
  javascriptreact = "JSX",
  python = "PY",
  rust = "RS",
  markdown = "MD",
  gitcommit = "GIT",
}

-- Language of the buffer when a server is attached, e.g. "󰐾 TS" (server names: :LspInfo),
-- tinted with the file icon's color (muted when there is no file icon)
---@param hl? string file icon highlight group from file_icon()
local function lsp(hl)
  if #vim.lsp.get_clients({ bufnr = 0 }) == 0 then
    return ""
  end
  local ft = vim.bo.filetype
  local label = lang_abbr[ft] or (ft ~= "" and ft:upper() or "LSP")
  return "%#" .. (hl or "StlMuted") .. "#" .. icons.lsp .. " " .. esc(label)
end

local function join(parts)
  local out = {}
  for _, p in ipairs(parts) do
    if p ~= "" then
      out[#out + 1] = p
    end
  end
  return table.concat(out, "%#StatusLine#  ")
end

-- Display width of a statusline chunk: drop %#Group# markers and unescape %%
local function width(chunk)
  return vim.api.nvim_strwidth((chunk:gsub("%%#[^#]*#", ""):gsub("%%%%", "%%")))
end

function M.render()
  local ok, line = pcall(function()
    -- The file icon colors both the file name and the LSP segment: look it up once
    local glyph, glyph_hl = file_icon()
    local left = join({ mode(), git() })
    local center = file(glyph, glyph_hl)
    -- Keep %l:%v so the bar redraws on cursor moves; measure it with the real values.
    -- line:col sits at the right edge; the LSP gets a slightly wider gap (3) on its left
    local pos = "%#StlPos#%l:%v"
    local pos_text = vim.fn.line(".") .. ":" .. vim.fn.virtcol(".")
    local before, lsp_seg = join({ diagnostics(), selection(), search(), macro() }), lsp(glyph_hl)
    local gap = before == "" and "" or ("%#StatusLine#" .. (lsp_seg ~= "" and "   " or "  "))
    local right = before .. gap .. join({ lsp_seg, pos }) .. " "
    -- Display widths, measured once
    local left_w, center_w = width(left), width(center)
    local right_w = width(right) - width(pos) + #pos_text
    -- Center the file name on the whole bar (global statusline = full width);
    -- if the sides are too wide, keep it 2 spaces after the left segments
    local pad = math.floor((vim.o.columns - center_w) / 2) - left_w
    if pad < 2 or left_w + pad + center_w + 2 + right_w > vim.o.columns then
      pad = 2
    end
    return left .. "%#StatusLine#" .. string.rep(" ", pad) .. center .. "%#StatusLine#%=" .. right
  end)
  -- Never break the UI: fall back to a plain line if a segment errors
  return ok and line or " %f %m%=%l:%v "
end

function M.setup()
  M.set_highlights()
  vim.o.statusline = "%!v:lua.require'config.statusline'.render()"

  local group = vim.api.nvim_create_augroup("NativeStatusline", { clear = true })
  local redraw = function()
    vim.cmd("redrawstatus")
  end
  vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = M.set_highlights })
  vim.api.nvim_create_autocmd({ "ModeChanged", "RecordingEnter", "DiagnosticChanged", "LspAttach" }, {
    group = group,
    callback = redraw,
  })
  -- reg_recording() still returns the register during RecordingLeave, and a detaching
  -- client is still listed during LspDetach: redraw once the event is done
  vim.api.nvim_create_autocmd({ "RecordingLeave", "LspDetach" }, {
    group = group,
    callback = function()
      vim.schedule(redraw)
    end,
  })
  vim.api.nvim_create_autocmd("User", { group = group, pattern = "GitSignsUpdate", callback = redraw })
end

return M
