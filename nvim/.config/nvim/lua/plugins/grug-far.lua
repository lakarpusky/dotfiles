-- grug-far.nvim: project-wide search and replace with live preview (<leader>s)
-- @see https://github.com/MagicDuck/grug-far.nvim
return {
  "MagicDuck/grug-far.nvim",
  cmd = "GrugFar",
  keys = {
    {
      "<leader>sr",
      function()
        require("grug-far").toggle_instance({ instanceName = "main" })
      end,
      desc = "Search and replace (toggle)",
    },
    {
      "<leader>sw",
      function()
        require("grug-far").open({
          instanceName = "main",
          prefills = { search = vim.fn.expand("<cword>") },
        })
      end,
      desc = "Search and replace word under cursor",
    },
  },
  opts = {
    windowCreationCommand = "botright vsplit | vertical resize 50",
    showCompactInputs = true, -- removes blank hint lines, cleaner layout
    showInputsTopPadding = false,
    showInputsBottomPadding = false,
    resultsSeparatorLineChar = "─",
    helpLine = { enabled = false }, -- no help keymaps bar (VS Code has none)
    folding = { foldcolumn = "0" }, -- no fold gutter, cleaner left edge
    resultLocation = { showNumberLabel = false }, -- no [42] labels on right
  },
  config = function(_, opts)
    require("grug-far").setup(opts)

    -- Keep grug-far out of the buffer list (<Tab> cycling, buffer picker)
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "grug-far",
      callback = function(ev)
        vim.bo[ev.buf].buflisted = false
      end,
    })

    -- Link to theme groups so a colorscheme change carries over
    local links = {
      GrugFarInputLabel = "Identifier",
      GrugFarInputPlaceholder = "Comment",
      GrugFarResultsHeader = "Title",
      GrugFarResultsStats = "Comment",
      GrugFarResultsPath = "Directory",
      GrugFarResultsLineNr = "LineNr",
      GrugFarResultsCursorLineNo = "CursorLineNr",
      GrugFarResultsMatch = "Search",
      GrugFarResultsMatchAdded = "DiffAdd",
      GrugFarResultsMatchRemoved = "DiffDelete",
    }
    for group, link in pairs(links) do
      vim.api.nvim_set_hl(0, group, { link = link })
    end
  end,
}
