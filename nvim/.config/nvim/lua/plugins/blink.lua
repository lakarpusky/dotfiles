-- blink.cmp: completion from LSP, snippets, path and buffer; project words on <C-g>
-- @see https://github.com/saghen/blink.cmp
return {
  "saghen/blink.cmp",
  -- lazy = false,
  event = { "InsertEnter", "CmdlineEnter" },
  dependencies = {
    "rafamadriz/friendly-snippets",
    "mikavilpas/blink-ripgrep.nvim",
    "xzbdmw/colorful-menu.nvim",
  },
  version = "1.*",
  ---@module 'blink.cmp'
  ---@type blink.cmp.Config
  opts = {
    keymap = {
      preset = "super-tab",
      -- Project-wide ripgrep words only on demand
      ["<C-g>"] = {
        function(cmp)
          cmp.show({ providers = { "ripgrep" } })
        end,
      },
    },
    completion = {
      -- Only match from the start of words (not middle), improves relevance
      keyword = { range = "prefix" },
      list = {
        selection = {
          preselect = true,
          -- Don't auto-insert on selection, wait for explicit confirm (better control)
          auto_insert = false,
        },
      },
      documentation = {
        auto_show = true,
        auto_show_delay_ms = 500,
        window = { border = "rounded" },
      },
      menu = {
        border = "rounded",
        max_height = 15,
        draw = {
          padding = 0,
          columns = { { "kind_icon" }, { "label", gap = 1 } },
          components = {
            label = {
              -- Wrapped in functions: this table is built when lazy.nvim reads the spec, before
              -- colorful-menu is loaded, so a direct require() here fails and drops the whole spec
              text = function(ctx)
                return require("colorful-menu").blink_components_text(ctx)
              end,
              highlight = function(ctx)
                return require("colorful-menu").blink_components_highlight(ctx)
              end,
            },
            kind_icon = {
              text = function(ctx)
                local icons = require("utils.icons").blink.kinds
                return icons[ctx.kind] or ""
              end,
            },
          },
        },
      },
    },

    -- Use Rust implementation for better fuzzy matching performance (falls back to Lua if unavailable)
    fuzzy = { implementation = "prefer_rust_with_warning" },
    signature = { enabled = true, window = { border = "rounded" } },
    cmdline = { enabled = true },

    appearance = {
      use_nvim_cmp_as_default = true,
      nerd_font_variant = "mono",
      kind_icons = require("utils.icons").blink.kinds,
    },

    sources = {
      default = { "lazydev", "lsp", "path", "snippets", "buffer" },
      providers = {
        lazydev = {
          name = "LazyDev",
          module = "lazydev.integrations.blink",
          score_offset = 100,
        },
        buffer = { max_items = 20 },
        ripgrep = { module = "blink-ripgrep", name = "Ripgrep", opts = {} },
        lsp = {
          fallbacks = {},
          should_show_items = true,
          max_items = 100,
          -- High score offset prioritizes LSP completions over other sources
          score_offset = 1000,
        },
        snippets = {
          max_items = 10,
          opts = {
            friendly_snippets = true,
            search_paths = { vim.fn.stdpath("config") .. "/snippets" },
            -- Share snippets across related filetypes (e.g., TS can use JS snippets)
            extended_filetypes = {
              typescript = { "javascript" },
              typescriptreact = { "javascript", "javascriptreact" },
              javascript = { "javascriptreact" },
              javascriptreact = { "javascript" },
            },
          },
        },
      },
    },
  },
  opts_extend = { "sources.default" },
}
