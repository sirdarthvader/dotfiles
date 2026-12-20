-- Backgrounds cleared so the terminal's translucency shows through.
local transparent_groups = {
  "Normal",
  "NormalNC",
  "NormalFloat",
  "SignColumn",
  "FloatBorder",
  "NeoTreeNormal",
  "NeoTreeNormalNC",
  "TreesitterContext",
  "NotifyBackground",
  "WhichKeyFloat",
  "SnacksPicker",
  "SnacksPickerList",
  "SnacksPickerPreview",
  "SnacksPickerInput",
  "SnacksPickerBorder",
  "WinBar",
  "WinBarNC",
  "StatusLine",
  "StatusLineNC",
  "TabLine",
  "TabLineFill",
}

-- Accents used by neo-tree.lua and ui.lua (file icons), in the Eldritch palette.
local neon = {
  NeoTreeDiagnosticError = { fg = "#f16c75", bold = true },
  NeoTreeDiagnosticWarn = { fg = "#f1fc79", bold = true },
  NeoTreeDiagnosticInfo = { fg = "#04d1f9" },
  NeoTreeDiagnosticHint = { fg = "#987afb" },
  NeoTreeGitAdded = { fg = "#37f499" },
  NeoTreeGitModified = { fg = "#f1fc79" },
  NeoTreeGitDeleted = { fg = "#f16c75" },
  NeoTreeGitRenamed = { fg = "#04d1f9" },
  NeoTreeGitUntracked = { fg = "#f94dff", italic = true },
  NeoTreeGitIgnored = { fg = "#7081d0" },
  NeoTreeGitUnstaged = { fg = "#f7c67f" },
  NeoTreeGitStaged = { fg = "#33c57f" },
  NeoTreeGitConflict = { fg = "#f265b5", bold = true },

  NeonCyan = { fg = "#04d1f9" },
  NeonYellow = { fg = "#f1fc79" },
  NeonTeal = { fg = "#39ddfd" },
  NeonOrange = { fg = "#f7c67f" },
  NeonPurple = { fg = "#987afb" },
  NeonPink = { fg = "#f94dff" },
  NeonRed = { fg = "#f16c75" },
}

return {
  -- Kanagawa Wave — kept available (not active)
  {
    "rebelot/kanagawa.nvim",
    lazy = true,
    opts = {
      theme = "wave",
      transparent = true,
    },
  },

  -- Eldritch, tuned to linkarzu's palette: near-black, neon accents, coloured markdown headings.
  -- Plain hex colours, so nothing depends on the theme's own colour names.
  {
    "eldritch-theme/eldritch.nvim",
    lazy = false,
    priority = 1000,
    -- `init` runs before any colorscheme loads, so this applies to every theme (`Space u C` to try one).
    init = function()
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("transparent_bg", { clear = true }),
        callback = function()
          for _, group in ipairs(transparent_groups) do
            local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
            hl.bg = nil
            vim.api.nvim_set_hl(0, group, hl)
          end
          for group, hl in pairs(neon) do
            vim.api.nvim_set_hl(0, group, hl)
          end
        end,
      })
    end,
    opts = {
      transparent = true,
      terminal_colors = true,
      styles = {
        comments = { italic = true },
        keywords = { italic = true },
        sidebars = "transparent",
        floats = "transparent",
      },
      on_highlights = function(hl)
        hl.Comment = { fg = "#b7bfce", italic = true }
        hl.LineNr = { fg = "#7081d0" }
        hl.CursorLineNr = { fg = "#f94dff", bold = true }
        hl.Visual = { fg = "#0a0a0a", bg = "#e9b3fd" }
        hl.NormalFloat = { bg = "none" }
        hl.FloatBorder = { fg = "#04d1f9", bg = "none" }

        -- Readable picker/tree colours on a transparent background
        hl.Directory = { fg = "#04d1f9", bold = true }
        hl.SnacksPickerDir = { fg = "#04d1f9", bold = true }
        hl.SnacksPickerFile = { fg = "#ebfafa" }
        hl.SnacksPickerPathHidden = { fg = "#7081d0" }
        hl.SnacksPickerGitStatusAdded = { fg = "#37f499" }
        hl.SnacksPickerGitStatusModified = { fg = "#f1fc79" }
        hl.SnacksPickerGitStatusDeleted = { fg = "#f16c75" }
        hl.SnacksPickerGitStatusUntracked = { fg = "#f94dff" }
        hl.SnacksPickerGitStatusIgnored = { fg = "#7081d0" }

        -- Markdown (render-markdown.nvim): each heading level gets neon text on a dark tint of it
        local headings = {
          { "#f94dff", "#2d244b" }, -- H1 pink on purple
          { "#37f499", "#10492d" }, -- H2 green
          { "#04d1f9", "#0c3a45" }, -- H3 cyan
          { "#987afb", "#241d45" }, -- H4 purple
          { "#e58f2a", "#3b2810" }, -- H5 orange
          { "#9ad900", "#26350a" }, -- H6 lime
        }
        for i, c in ipairs(headings) do
          hl["@markup.heading." .. i .. ".markdown"] = { fg = c[1], bold = true }
          hl["RenderMarkdownH" .. i] = { fg = c[1] }
          hl["RenderMarkdownH" .. i .. "Bg"] = { bg = c[2] }
        end
        hl.RenderMarkdownBullet = { fg = "#f94dff" }
        hl.RenderMarkdownCode = { bg = "#1f1f1f" }
      end,
    },
  },

  -- Tokyo Night is gone: LazyVim installs it by default, so turn it off.
  { "folke/tokyonight.nvim", enabled = false },

  -- Set eldritch as the active colorscheme
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "eldritch",
    },
  },
}
