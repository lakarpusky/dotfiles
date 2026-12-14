-- --------
-- source: https://github.com/milanglacier/minuet-ai.nvim
-- --------------------------------------------------------
-- Inline (ghost text) code completion via LM Studio + Qwen2.5-Coder-1.5B (base)
--
return {
  "milanglacier/minuet-ai.nvim",
  lazy = false,
  config = function()
    require("minuet").setup({
      provider = "openai_fim_compatible",
      n_completions = 1, -- one suggestion: saves resources on a local model
      context_window = 512, -- characters around the cursor; raise if suggestions lack context

      provider_options = {
        openai_fim_compatible = {
          name = "LM Studio",
          end_point = "http://localhost:8012/v1/completions",
          api_key = "TERM", -- env var name; any always-set var works for local servers
          model = "PLACEHOLDER", -- replace with the exact API identifier from LM Studio
          optional = {
            max_tokens = 56,
            top_p = 0.9,
            stop = { "<|endoftext|>", "<|fim_pad|>", "<|file_sep|>" },
          },
          template = {
            -- Build the Qwen2.5-Coder FIM prompt by hand; suffix field disabled
            prompt = function(before, after, _)
              return "<|fim_prefix|>" .. before .. "<|fim_suffix|>" .. after .. "<|fim_middle|>"
            end,
            suffix = false,
          },
        },
      },

      virtualtext = {
        auto_trigger_ft = {
          "javascript",
          "javascriptreact",
          "typescript",
          "typescriptreact",
          "lua",
        },
        keymap = {
          accept = "<A-y>", -- whole suggestion
          accept_line = "<A-l>", -- one line
          next = "<A-]>", -- next suggestion / trigger manually
          prev = "<A-[>",
          dismiss = "<A-e>",
        },
      },
    })
  end,
}
