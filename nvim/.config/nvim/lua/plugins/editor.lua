-- Editor: autopairs, multi-cursor, auto tags, comments, debug print, sticky context
return {
  -- nvim-autopairs: auto-closes brackets and quotes (paused while the completion menu is open)
  -- @see https://github.com/windwp/nvim-autopairs
  {
    "windwp/nvim-autopairs",
    event = { "InsertEnter" },
    dependencies = { "saghen/blink.cmp" },
    config = function()
      local autopairs = require("nvim-autopairs")

      autopairs.setup({
        check_ts = true,
        ts_config = {
          lua = { "string" },
          javascript = { "template_string" },
          javascriptreact = { "template_string" },
          typescript = { "template_string" },
          typescriptreact = { "template_string" },
          java = false,
        },
        enable_afterquote = true,
        enable_check_bracket_line = false, -- Don't add pairs if it already has a close pair
      })

      -- Integrate with blink.cmp - Hook into blink's completion events
      vim.api.nvim_create_autocmd("User", {
        pattern = "BlinkCmpCompletionMenuOpen",
        callback = function()
          autopairs.disable()
        end,
      })

      vim.api.nvim_create_autocmd("User", {
        pattern = "BlinkCmpCompletionMenuClose",
        callback = function()
          autopairs.enable()
        end,
      })
    end,
  },

  -- vim-visual-multi: multi-cursor; <C-n> selects the word and adds the next match, q skips
  -- @see https://github.com/mg979/vim-visual-multi
  {
    "mg979/vim-visual-multi",
    branch = "master",
    keys = {
      { "<C-n>", mode = { "n", "v" } },
      { "<leader>cm", "<Plug>(VM-Find-Under)", remap = true, desc = "Multi-cursor on word" },
    },
    init = function()
      vim.g.VM_maps = {
        ["Find Under"] = "<C-n>",
        ["Find Subword Under"] = "<C-n>",
        ["Select All"] = "<C-S-l>",
      }
      vim.g.VM_default_mappings = 0
    end,
  },

  -- nvim-ts-autotag: auto-closes and renames HTML/JSX tags
  -- @see https://github.com/windwp/nvim-ts-autotag
  {
    "windwp/nvim-ts-autotag",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      opts = {
        enable_close = true,
        enable_rename = true,
        enable_close_on_slash = true,
      },
    },
  },

  -- ts-comments.nvim: JSX/TSX-aware commentstring for native gc
  -- @see https://github.com/folke/ts-comments.nvim
  {
    "folke/ts-comments.nvim",
    event = "VeryLazy",
    opts = {},
    -- Remap <leader>/ to use native gc (now enhanced by ts-comments)
    keys = {
      { "<leader>/", "gcc", mode = "n", remap = true, desc = "Toggle comment" },
      { "<leader>/", "gc", mode = "v", remap = true, desc = "Toggle comment" },
    },
  },

  -- printer.nvim: inserts a debug print for the variable under the cursor (gp)
  -- @see https://github.com/rareitems/printer.nvim
  {
    "rareitems/printer.nvim",
    event = "BufEnter",
    ft = { "lua", "javascript", "typescript", "javascriptreact", "typescriptreact" },
    keys = { { "gp", mode = { "n", "v" } } },
    config = function()
      local formatter = function(inside, variable)
        return string.format("console.log('%s: ', %s);", inside, variable)
      end

      require("printer").setup({
        keymap = "gp",
        -- behavior = "yank",
        formatters = {
          lua = function(inside, variable)
            return string.format('print("%s: " .. %s)', inside, variable)
          end,
          javascript = formatter,
          typescript = formatter,
          javascriptreact = formatter,
          typescriptreact = formatter,
        },
        add_to_inside = function(text)
          return string.format("[L%s] %s", vim.fn.line("."), text)
        end,
      })
    end,
  },

  -- nvim-treesitter-context: pins the current function/class header while scrolling
  -- @see https://github.com/nvim-treesitter/nvim-treesitter-context
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      max_lines = 3, -- cap at 3 lines so it doesn't eat screen space
      min_window_height = 20, -- skip tiny windows (terminals, quickfix, etc.)
      line_numbers = false, -- cleaner without line numbers in context bar
      trim_scope = "outer",
      mode = "cursor",
      separator = "─", -- visual separator between context and content
      zindex = 20,
    },
  },
}
