return {
  -- nvim-treesitter: parser install plus treesitter highlight, folds and indent
  -- @see https://github.com/nvim-treesitter/nvim-treesitter
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup({
        install_dir = vim.fn.stdpath("data") .. "/site",
      })

      local parsers = {
        "editorconfig",
        "git_config",
        "gitcommit",
        "gitignore",
        "bash",
        "javascript",
        "typescript",
        "tsx",
        "html",
        "css",
        "scss",
        "json",
        "jsdoc",
        "lua",
        "luadoc",
        "markdown",
        "markdown_inline",
        "vim",
        "vimdoc",
        "yaml",
        "regex",
        "comment",
        "toml",
        "python",
        "rust",
        "ron",
      }
      require("nvim-treesitter").install(parsers)

      -- Register parsers for filetypes whose names differ from the parser name.
      vim.treesitter.language.register("javascript", { "javascriptreact" })
      vim.treesitter.language.register("tsx", { "typescriptreact" })
      vim.treesitter.language.register("git_config", { "gitconfig" })
      vim.treesitter.language.register("bash", { "sh", "zsh" })

      -- Start treesitter for every filetype these parsers serve (incl. the registrations above).
      -- Injection-only parsers (jsdoc, regex, comment...) just add filetype names that never match.
      local filetypes = {}
      for _, lang in ipairs(parsers) do
        vim.list_extend(filetypes, vim.treesitter.language.get_filetypes(lang))
      end

      vim.api.nvim_create_autocmd("FileType", {
        pattern = filetypes,
        callback = function()
          vim.treesitter.start()
          -- folding is set globally in config/options.lua
          vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end,
      })
    end,
  },
}
