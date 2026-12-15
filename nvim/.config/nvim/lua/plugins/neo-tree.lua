-- neo-tree.nvim: file explorer sidebar (<leader>e)
-- @see https://github.com/nvim-neo-tree/neo-tree.nvim
return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
  },
  cmd = "Neotree",
  ---@module 'neo-tree'
  ---@type neotree.Config
  opts = {},
  config = function()
    -- Disable netrw early to avoid conflicts
    vim.g.loaded_netrw = 1
    vim.g.loaded_netrwPlugin = 1

    local neo_tree = require("neo-tree")

    neo_tree.setup({
      popup_border_style = "rounded",
      open_files_do_not_replace_types = { "terminal", "trouble", "qf" },
      default_component_configs = {
        indent = {
          -- Dashed, barely-visible guides (color: NeoTreeIndentMarker in vscode.lua)
          with_markers = true,
          indent_marker = "┊",
          last_indent_marker = "╰",
          with_expanders = true,
          expander_collapsed = "",
          expander_expanded = "",
        },
        modified = { symbol = "[+]", highlight = "NeoTreeModified" },
        git_status = {
          symbols = {
            added = "",
            modified = "M",
            deleted = "D",
            renamed = "R",
            untracked = "U",
            ignored = "",
            unstaged = "",
            staged = "",
            conflict = "C",
          },
        },
        file_size = { enabled = false },
        type = { enabled = false },
        last_modified = { enabled = false },
        created = { enabled = false },
        symlink_target = { enabled = false },
      },
      window = {
        width = 50,
        mappings = {
          -- Only differences from neo-tree's defaults
          ["o"] = "open",
          ["<C-t>"] = "open_tabnew",
          ["."] = "set_root",
          ["P"] = { "toggle_preview", config = { use_float = true } },
        },
      },
      nesting_rules = {},
      filesystem = {
        follow_current_file = { enabled = true, leave_dirs_open = true },
        filtered_items = {
          visible = true,
          hide_dotfiles = false,
          hide_gitignored = true,
          never_show = {
            ".git",
            "node_modules",
            ".cache",
            "dist",
            "build",
            ".DS_Store",
            "thumbs.db",
            ".umi",
          },
          always_show = { ".gitignore", ".env" },
        },
      },
      buffers = {
        follow_current_file = { enabled = true },
        group_empty_dirs = true,
      },
      git_status = {
        window = { position = "float" },
        update_on_cursor_hold = true,
        debounce_delay = 50,
      },
      sort_function = function(a, b)
        -- Handle nil cases
        if not a.path or not b.path then
          return false
        end

        -- Extract names from paths
        local a_name = vim.fn.fnamemodify(a.path, ":t")
        local b_name = vim.fn.fnamemodify(b.path, ":t")

        -- Directories first
        if a.type == "directory" and b.type ~= "directory" then
          return true
        elseif b.type == "directory" and a.type ~= "directory" then
          return false
        end

        -- Lowercase first, then uppercase
        local a_lower = a_name:lower()
        local b_lower = b_name:lower()

        if a_lower == b_lower then
          return a_name > b_name
        end

        return a_lower < b_lower
      end,
    })
  end,
}
