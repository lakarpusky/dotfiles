-- Global plugins: shared by the whole config, dependencies of other specs, editor-wide behavior
return {
  -- plenary.nvim: Lua utility library required by other plugins
  -- @see https://github.com/nvim-lua/plenary.nvim
  { "nvim-lua/plenary.nvim" },

  -- which-key.nvim: key hint popup for leader groups
  -- @see https://github.com/folke/which-key.nvim
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      win = { border = "rounded" },
      icons = { rules = false, breadcrumb = " ", separator = "󱦰 ", group = "󰹍 " },
    },
  },

  -- schemastore.nvim: JSON/YAML schemas for jsonls and yamlls
  -- @see https://github.com/b0o/schemastore.nvim
  { "b0o/schemastore.nvim", ft = { "json", "yaml" }, lazy = true, version = false },

  -- nvim-surround: add/change/delete surroundings (ys, cs, ds, visual S)
  -- @see https://github.com/kylechui/nvim-surround
  { "kylechui/nvim-surround", version = "^3.0.0", event = { "BufReadPre", "BufNewFile" }, config = true },

  -- mini.icons: file and kind icons; also stands in for nvim-web-devicons
  -- @see https://github.com/echasnovski/mini.icons
  {
    "echasnovski/mini.icons",
    lazy = false,
    config = function()
      require("mini.icons").setup()
      MiniIcons.mock_nvim_web_devicons()
    end,
  },

  -- flash.nvim: jump labels on s/S; f/t stay native
  -- @see https://github.com/folke/flash.nvim
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    ---@type Flash.Config
    -- f/F/t/T and ;/, belong to treesitter-textobjects' repeatable moves
    opts = { modes = { char = { enabled = false } } },
    keys = {
      -- stylua: ignore start
    { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
    -- visual S stays with nvim-surround
    { "S", mode = { "n", "o" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
    { "r", mode = "o", function() require("flash").remote() end, desc = "Remote Flash" },
    { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Treesitter Search" },
    { "<c-s>", mode = { "c" }, function() require("flash").toggle() end, desc = "Toggle Flash Search" },
      --stylua: ignore end
    },
  },

  -- vim-rooter: sets each window's cwd to the git root
  -- @see https://github.com/airblade/vim-rooter
  {
    "airblade/vim-rooter",
    event = "VeryLazy",
    config = function()
      vim.g.rooter_silent_chdir = 1
      vim.g.rooter_cd_cmd = "lcd"
      vim.g.rooter_resolve_links = 1
      vim.g.rooter_patterns = { ".git", ".git/" }
    end,
  },
}
