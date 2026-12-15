-- Autocmd helper: one call per autocmd; each named group is created (and cleared) once.
--
--   local au = require("utils.autocmd")
--   au("HighlightYank", "TextYankPost", function() ... end)
--   au("Lint", { "BufEnter", "BufWritePost" }, { pattern = "*.css", callback = fn })
local M = {}

local groups = {} ---@type table<string, integer>

--- Augroup id by name. Cleared the first time it's requested in a session,
--- so several autocmds can share a group without wiping each other.
---@param name string
---@return integer
function M.group(name)
  if not groups[name] then
    groups[name] = vim.api.nvim_create_augroup(name, { clear = true })
  end
  return groups[name]
end

--- Create an autocmd in a named group.
---@param group string
---@param events string|string[]
---@param spec function|vim.api.keyset.create_autocmd callback, or any nvim_create_autocmd options
---@return integer autocmd id
function M.au(group, events, spec)
  local opts = type(spec) == "function" and { callback = spec } or vim.tbl_extend("force", {}, spec)
  opts.group = M.group(group)
  return vim.api.nvim_create_autocmd(events, opts)
end

return setmetatable(M, {
  __call = function(_, ...)
    return M.au(...)
  end,
})
