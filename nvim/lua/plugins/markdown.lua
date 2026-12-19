return {
  {
    "mfussenegger/nvim-lint",
    -- Style complaints stay a sign in the margin and an underline, not text across the line.
    -- See one with <leader>cd (line diagnostics) or ]d / [d.
    init = function()
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "markdown",
        once = true,
        callback = function()
          vim.diagnostic.config({ virtual_text = false }, require("lint").get_namespace("markdownlint-cli2"))
        end,
      })
    end,
    opts = {
      linters = {
        ["markdownlint-cli2"] = {
          args = { "--config", vim.fn.stdpath("config") .. "/.markdownlint.jsonc", "-" },
          -- Daily AI notes are a log of prompts, not documents: don't lint them at all.
          condition = function(ctx)
            return not vim.startswith(ctx.filename, vim.fn.expand("~/notes/ai/"))
          end,
        },
      },
    },
  },

  -- In-editor rendering. LazyVim ships it minimal (no heading icons, no checkboxes); turn those back on.
  {
    "MeanderingProgrammer/render-markdown.nvim",
    opts = {
      heading = { icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " } },
      checkbox = { enabled = true },
      pipe_table = { preset = "round" },
    },
  },

  -- Images and ```mermaid blocks drawn inline (Ghostty graphics via tmux passthrough).
  -- Needs `magick` for non-PNG images and `mmdc` for mermaid; see :checkhealth snacks.
  {
    "folke/snacks.nvim",
    opts = { image = { enabled = true } },
  },
}
