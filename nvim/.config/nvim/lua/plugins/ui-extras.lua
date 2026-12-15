-- UI extras: colorizer, rainbow delimiters, todo comments (word highlight: Snacks words)
return {
  -- nvim-colorizer.lua: color previews for hex/rgb values
  -- @see https://github.com/catgoose/nvim-colorizer.lua
  {
    "catgoose/nvim-colorizer.lua",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      require("colorizer").setup({
        filetypes = {
          "css",
          "scss",
          "html",
          "javascript",
          "typescript",
          "typescriptreact",
          "javascriptreact",
          "lua",
        },
        buftypes = { "!prompt", "!popup" }, -- Disable for large files
        user_default_options = {
          RGB = true,
          RRGGBB = true,
          names = false,
          rgb_fn = true,
          css = true,
          css_fn = true,
          mode = "virtualtext",
          virtualtext = "",
        },
      })
    end,
  },

  -- rainbow-delimiters.nvim: rainbow brackets (off in JSX/TSX/HTML)
  -- @see https://github.com/hiphish/rainbow-delimiters.nvim
  {
    "hiphish/rainbow-delimiters.nvim",
    event = { "BufReadPost", "BufNewFile" },
    submodules = false, -- Skip test submodule
    config = function()
      require("rainbow-delimiters.setup").setup({
        strategy = {
          [""] = require("rainbow-delimiters").strategy["global"],
          jsx = require("rainbow-delimiters").strategy["noop"],
          tsx = require("rainbow-delimiters").strategy["noop"],
          html = require("rainbow-delimiters").strategy["noop"],
        },
        query = {
          [""] = "rainbow-delimiters",
          jsx = "rainbow-parens",
          tsx = "rainbow-parens",
        },
      })
    end,
  },

  -- todo-comments.nvim: highlights and searches TODO/FIX/NOTE comments (<leader>ft)
  -- @see https://github.com/folke/todo-comments.nvim
  {
    "folke/todo-comments.nvim",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require("todo-comments").setup({
        signs = true,
        sign_priority = 8,
        keywords = {
          FIX = { color = "error", alt = { "FIXME", "BUG", "FIXIT", "ISSUE" } },
          TODO = { color = "info" },
          HACK = { color = "warning" },
          WARN = { color = "warning", alt = { "WARNING", "XXX" } },
          PERF = { alt = { "OPTIM", "PERFORMANCE", "OPTIMIZE" } },
          NOTE = { color = "hint", alt = { "INFO" } },
          TEST = { color = "test", alt = { "TESTING", "PASSED", "FAILED" } },
        },
      })
    end,
    keys = {
    -- stylua: ignore start
    { "<leader>ft", function () Snacks.picker.todo_comments() end, desc = "Todo comments" },
    { "<leader>fT", function () Snacks.picker.todo_comments({ keywords = { "TODO", "FIX", "FIXME" } }) end, desc = "Todo/Fix only" },
    { "]t", function() require("todo-comments").jump_next() end, desc = "Next todo" },
    { "[t", function() require("todo-comments").jump_prev() end, desc = "Previous todo" },
    },
  },
}
