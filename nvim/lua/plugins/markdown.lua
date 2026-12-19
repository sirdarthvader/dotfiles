return {
  -- No markdownlint anywhere: LazyVim's markdown extra adds it as a linter and as a formatter
  -- (fixes on save). Its document style rules only got in the way of reading.
  {
    "mfussenegger/nvim-lint",
    opts = function(_, opts)
      opts.linters_by_ft = opts.linters_by_ft or {}
      opts.linters_by_ft.markdown = {}
    end,
  },
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      for _, ft in ipairs({ "markdown", "markdown.mdx" }) do
        opts.formatters_by_ft[ft] = vim.tbl_filter(function(f)
          return f ~= "markdownlint-cli2"
        end, opts.formatters_by_ft[ft] or {})
      end
    end,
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
