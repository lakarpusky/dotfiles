-- Git: gitsigns, diffview (review, file history, merge conflicts)
return {
  -- gitsigns.nvim: git signs, hunk actions (<leader>h) and inline blame toggle (<leader>ub)
  -- @see https://github.com/lewis6991/gitsigns.nvim
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    keys = {
      -- stylua: ignore start
      { "]h", function() require("gitsigns").nav_hunk("next") end, desc = "Next hunk" },
      { "[h", function() require("gitsigns").nav_hunk("prev") end, desc = "Prev hunk" },
      -- stage_hunk on a staged hunk unstages it (replaces undo_stage_hunk)
      { "<leader>hs", "<cmd>Gitsigns stage_hunk<CR>", desc = "Stage/unstage hunk" },
      { "<leader>hr", "<cmd>Gitsigns reset_hunk<CR>", desc = "Reset hunk" },
      { "<leader>hp", "<cmd>Gitsigns preview_hunk<CR>", desc = "Preview hunk" },
      -- stylua: ignore end
    },
    config = function()
      require("gitsigns").setup({
        -- Inline blame (author, time, summary) at the end of the current line; <leader>ub toggles it
        current_line_blame = true,
        current_line_blame_opts = { virt_text = true, virt_text_pos = "eol", delay = 200, ignore_whitespace = false },
        current_line_blame_formatter = "<author>, <author_time:%R> - <summary>",
      })
    end,
  },

  -- diffview.nvim: diff review, merges and file history (<leader>gv, <leader>gH)
  -- @see https://github.com/sindrets/diffview.nvim
  {
    "sindrets/diffview.nvim",
    lazy = true,
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
    keys = {
      { "<leader>gH", "<cmd>DiffviewFileHistory %<CR>", desc = "File history (Diffview)" },
      {
        "<leader>gv",
        function()
        -- stylua: ignore start
        if next(require("diffview.lib").views) == nil then vim.cmd("DiffviewOpen")
        else vim.cmd("DiffviewClose") end
          -- stylua: ignore end
        end,
        desc = "Diffview (toggle)",
      },
    },
    config = function()
      require("diffview").setup({
        view = { file_history = { layout = "diff2_vertical" } },
        default_args = { DiffviewFileHistory = { "--max-count=100" } },
      })
    end,
  },
}
