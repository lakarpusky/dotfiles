-- snacks.nvim: picker, terminal, toggles, notifier, statuscolumn, zen and git helpers
-- @see https://github.com/folke/snacks.nvim
return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  ---@type snacks.Config
  opts = {
    bigfile = { enabled = true },
    input = { enabled = true },
    quickfile = { enabled = true },
    words = { enabled = true },
    rename = { enabled = true },
    picker = {
      enabled = true,
      -- File name before its folder, in every picker
      formatters = { file = { filename_first = true } },
      win = {
        input = {
          keys = {
            -- Cmd+Backspace (Rex sends Ctrl+U) clears the input like anywhere else in insert mode;
            -- Snacks' default makes it scroll the list, which left the old search on screen
            ["<c-u>"] = false,
          },
        },
      },
      sources = {
        -- Smart = open buffers + recent files + project files. Recent files are
        -- global (oldfiles), so keep only the ones inside the current project.
        smart = {
          multi = { "buffers", { source = "recent", filter = { cwd = true } }, "files" },
        },
        -- Preview hidden for grep: on results with a position, Snacks' preview runs
        -- `norm! zzze` while you type in the prompt buffer, and on Nvim 0.12 that moves the
        -- input cursor to the start (first letter ends up last). <a-p> shows the preview.
        grep = { hidden = true, layout = { hidden = { "preview" } } },
        grep_word = { hidden = true, layout = { hidden = { "preview" } } },
        -- Dotfiles are project files too (Stow repos live under .config/). Snacks always
        -- excludes .git, and gitignored files stay out (ignored = false). Smart's file list
        -- uses this source, so it follows.
        files = { hidden = true },
      },
    },

    progress = { enabled = true },
    lsp = { enabled = false },
    scroll = { enabled = false },
    explorer = { enabled = false },

    statuscolumn = {
      enabled = true,
      left = { "mark", "sign" },
      right = { "fold", "git" },
      folds = {
        open = false, -- markers only on closed folds
        git_hl = false,
      },
      git = {
        patterns = { "GitSign", "MiniDiffSign" },
      },
    },

    -- No dashboard: `nvim` inside a git project opens the smart picker (config/autocmds.lua)
    dashboard = { enabled = false },

    fold = {
      enabled = true,
      text = {
        -- Custom fold text without line numbers
        transform = function(virtText, lnum, endLnum, width)
          local lines = (" ... [%d lines] "):format(endLnum - lnum + 1)
          local firstLine = table.concat(vim.tbl_map(function(chunk)
            return chunk[1]
          end, virtText))
          return firstLine .. lines
        end,
      },
    },

    win = {
      -- Default for every Snacks window, including the picker's outer layout box.
      -- Keep "none": the picker's inner boxes and the styles below draw their own borders.
      border = "none",
      backdrop = false,
      wo = {
        wrap = true,
        linebreak = true,
        cursorline = true,
        winhighlight = "NormalFloat:NormalFloat,FloatBorder:FloatBorder",
      },
    },

    notifier = {
      enabled = true,
      -- timeout = 3000, -- auto-dismiss
      style = "compact",
      win = { backdrop = { transparent = true } },
    },

    toggle = {
      which_key = true,
      notify = false,
      icons = { enabled = " ", disabled = " " },
      color = { enabled = "green", disabled = "yellow" },
    },

    zen = {
      enabled = true,
      win = { width = 100 },
      minimal = true,
      toggles = { dim = false },
      show = { statusline = false, tabline = false },
    },

    styles = {
      zen = {
        backdrop = { transparent = false },
        wo = {
          number = false,
          signcolumn = "no",
          cursorcolumn = false,
          relativenumber = false,
        },
      },

      notification = {
        border = "rounded",
        wo = {
          -- spell = false,
          -- winblend = 60,
          wrap = true,
          winhl = "Normal:SnacksNotifierInfo",
        },
      },

      documentation = {
        border = "rounded",
        backdrop = false,
        height = 0.4,
        max_height = 30,
        min_height = 5,
        wo = {
          wrap = true,
          linebreak = true,
          conceallevel = 2,
          concealcursor = "n",
          winhighlight = "NormalFloat:NormalFloat,FloatBorder:FloatBorder",
        },
      },

      float = {
        border = "rounded",
        backdrop = false,
        relative = "editor",
        wo = {
          wrap = true,
          linebreak = true,
        },
      },

      picker = {
        border = "rounded",
        backdrop = false,
      },

      input = {
        border = "rounded",
        wo = {
          winhl = "NormalFloat:Normal,FloatBorder:FloatBorder",
        },
      },
    },
  },
  config = function(_, opts)
    require("snacks").setup(opts)
    -- Toggles (<leader>u): off-by-default UI that you turn on when needed
    local gs = function()
      return package.loaded.gitsigns and require("gitsigns.config").config or {}
    end

    Snacks.toggle({
      name = "Git blame (line)",
      get = function()
        return gs().current_line_blame == true
      end,
      set = function(state)
        require("gitsigns").toggle_current_line_blame(state)
      end,
    }):map("<leader>ub")

    Snacks.toggle.inlay_hints():map("<leader>uh")
    Snacks.toggle({
      name = "Diagnostic lines",
      get = function()
        return vim.diagnostic.config().virtual_lines ~= false
      end,
      set = function(state)
        -- Lines replace the cursor-line text instead of duplicating it
        vim.diagnostic.config({
          virtual_lines = state,
          virtual_text = not state and require("utils.lsp").virtual_text or false,
        })
      end,
    }):map("<leader>uv")

    Snacks.toggle({
      name = "Code lens",
      get = function()
        return vim.g.codelens_enabled == true
      end,
      set = function(state)
        require("utils.lsp").set_codelens(state)
      end,
    }):map("<leader>ul")

    Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
    Snacks.toggle.zen():map("<leader>uz")

    vim.o.statuscolumn = '%!v:lua.require("snacks.statuscolumn").get()'
  end,
  keys = {
    -- stylua: ignore start
    -- Find (picker hub)
    { "<leader><space>", function() Snacks.picker.smart() end, desc = "Smart find" },
    { "<leader>ff", function() Snacks.picker.files() end, desc = "Files" },
    { "<leader>fr", function() Snacks.picker.recent() end, desc = "Recent files" },
    { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Buffers" },
    { "<leader>fg", function() Snacks.picker.grep() end, desc = "Grep" },
    { "<leader>fw", function() Snacks.picker.grep_word() end, desc = "Grep word", mode = { "n", "x" } },
    { "<leader>fs", function() Snacks.picker.lsp_workspace_symbols() end, desc = "Workspace symbols" },
    { "<leader>fc", function() Snacks.picker.commands() end, desc = "Commands" },
    { "<leader>fp", function() Snacks.picker.pickers() end, desc = "All pickers" },
    { "<leader>fR", function() Snacks.picker.resume() end, desc = "Resume last picker" },
    { "<leader>p", function() Snacks.picker.projects() end, desc = "Projects" },
    -- Open editors (VS Code style): open buffers in a centered float, most recent first,
    -- file name first and its folder dimmed after it. Enter switches, dd (list) / <C-x> (input) closes.
    { "<leader>eb", function()
      -- Height fits the open files (up to 10 rows, then the list scrolls)
      -- + input line, its separator and the box border (top + bottom)
      local rows = math.min(math.max(#vim.fn.getbufinfo({ buflisted = 1 }), 1), 10)
      Snacks.picker.buffers({
        title = "Open Editors",
        -- Buffer flags (%a, #h) without the buffer number
        format = function(item, picker)
          local ret = Snacks.picker.format.buffer(item, picker)
          table.remove(ret, 1) -- buffer number
          table.remove(ret, 1) -- its spacer
          return ret
        end,
        layout = {
          hidden = { "preview" },
          layout = {
            -- Same structure as the default picker: borderless root, bordered inner box
            box = "vertical",
            backdrop = false,
            width = 60,
            min_width = 60,
            max_width = 80,
            height = rows + 4,
            {
              box = "vertical",
              border = true,
              title = "{title}",
              title_pos = "center",
              { win = "input", height = 1, border = "bottom" },
              { win = "list", border = "none" },
            },
            { win = "preview", border = true },
          },
        },
      })
    end, desc = "Open editors" },

    -- Git: browse in the picker, stage/commit in lazygit, review in Diffview (<leader>gv)
    { "<leader>gs", function() Snacks.picker.git_status() end, desc = "Status" },
    { "<leader>gl", function() Snacks.picker.git_log() end, desc = "Log" },
    { "<leader>gf", function() Snacks.picker.git_log_file() end, desc = "File history" },
    { "<leader>gc", function() Snacks.picker.git_branches() end, desc = "Branches (checkout)" },
    { "<leader>gb", function() Snacks.git.blame_line() end, desc = "Blame line" },
    { "<leader>gB", function() Snacks.gitbrowse() end, desc = "Open in browser" },
    { "<leader>gg", function() Snacks.lazygit() end, desc = "Lazygit" },
    { "<leader>gL", function() Snacks.lazygit.log() end, desc = "Lazygit log" },

    -- LSP navigation (grr/gri replace the built-in defaults with picker versions)
    { "gd", function() Snacks.picker.lsp_definitions() end, desc = "Goto definition" },
    { "gD", function() Snacks.picker.lsp_declarations() end, desc = "Goto declaration" },
    { "gy", function() Snacks.picker.lsp_type_definitions() end, desc = "Goto type definition" },
    { "grr", function() Snacks.picker.lsp_references() end, desc = "References" },
    { "gri", function() Snacks.picker.lsp_implementations() end, desc = "Implementations" },

    { "]]", function() Snacks.words.jump(vim.v.count1) end, desc = "Next reference", mode = { "n", "t" } },
    { "[[", function() Snacks.words.jump(-vim.v.count1) end, desc = "Prev reference", mode = { "n", "t" } },
    -- stylua: ignore end
  },
}
