-- Buffer-local keymaps for specific files, registered with which-key.
-- Attached once per buffer from lua/config/autocmds.lua (group "FileMaps").
local M = {}

-- package.json: dependency actions (package-info) + yarn scripts
function M.package_json(bufnr)
  local wk = require("which-key")
  local pi = function(action)
    return function()
      require("package-info")[action]()
    end
  end
  wk.add({
    { "<leader>n", group = "package.json", buffer = bufnr },
    -- dependencies (package-info)
    { "<leader>ns", pi("show"), desc = "Show versions", buffer = bufnr },
    { "<leader>nu", pi("update"), desc = "Update dependency", buffer = bufnr },
    { "<leader>nd", pi("delete"), desc = "Delete dependency", buffer = bufnr },
    { "<leader>ni", pi("install"), desc = "Install new dependency", buffer = bufnr },
    { "<leader>nc", pi("change_version"), desc = "Change version", buffer = bufnr },
    -- scripts (yarn)
    { "<leader>nI", "<cmd>!yarn install<cr>", desc = "yarn install", buffer = bufnr },
    { "<leader>nr", "<cmd>!yarn run<cr>", desc = "yarn run (list scripts)", buffer = bufnr },
    { "<leader>nt", "<cmd>!yarn test<cr>", desc = "yarn test", buffer = bufnr },
    { "<leader>nb", "<cmd>!yarn build<cr>", desc = "yarn build", buffer = bufnr },
    { "<leader>nD", "<cmd>!yarn dev<cr>", desc = "yarn dev", buffer = bufnr },
  })
end

-- Test files: run jest through yarn (neotest stays on <leader>t)
function M.jest(bufnr)
  local wk = require("which-key")
  wk.add({
    { "<leader>j", group = "jest", buffer = bufnr },
    { "<leader>jt", "<cmd>!yarn test %<cr>", desc = "Test Current File", buffer = bufnr },
    { "<leader>ja", "<cmd>!yarn test<cr>", desc = "Test All", buffer = bufnr },
    { "<leader>jw", "<cmd>!yarn test --watch<cr>", desc = "Test Watch", buffer = bufnr },
    { "<leader>jc", "<cmd>!yarn test --coverage<cr>", desc = "Test Coverage", buffer = bufnr },
  })
end

return M
