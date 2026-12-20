-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Daily AI notes (lua/config/notes.lua). The capture popup itself is tmux prefix v.
local notes = function(fn) return function() require("config.notes")[fn]() end end
local map = vim.keymap.set
map("n", "<leader>oo", notes("open"), { desc = "Today's note (this repo)" })
map("n", "<leader>oa", notes("today_all"), { desc = "Today's notes (all repos)" })
map("n", "<leader>o/", notes("search"), { desc = "Search all notes" })
map("n", "<leader>os", notes("send_entry"), { desc = "Send entry to Claude" })
map("n", "<leader>od", notes("dictate"), { desc = "Dictate at the cursor (vox)" })
pcall(function() require("which-key").add({ { "<leader>o", group = "notes" } }) end)

-- Review notes (lua/config/review.lua): mark up Claude's changes as you read, then send them all at once.
local review = function(fn) return function() require("config.review")[fn]() end end
map("n", "<leader>ar", function()
  local l = vim.fn.line(".")
  require("config.review").edit(l, l)
end, { desc = "Review note: add / edit" })
map("x", "<leader>ar", function()
  local a, b = vim.fn.line("v"), vim.fn.line(".")
  vim.cmd("normal! \27") -- leave Visual mode first
  require("config.review").edit(a, b)
end, { desc = "Review note on the selection" })
map("n", "<leader>al", review("list"), { desc = "Review notes: list" })
map("n", "<leader>aR", review("send"), { desc = "Review notes: send all to Claude" })

-- nvim 0.13: restart in place; windows and buffers come back (ZR does the same).
map("n", "<leader>qr", "<cmd>restart<cr>", { desc = "Restart nvim (keeps windows)" })

-- nvim 0.13 multicursor (Q, zq): its own clear key is <C-l>, which moves to the right pane here,
-- so Esc in Normal mode drops the extra cursors too (gQ brings them back). The rest is LazyVim's Esc.
local cursors = vim.api.nvim_create_namespace("nvim.multicursor")
map("n", "<esc>", function()
  vim.api.nvim_buf_clear_namespace(0, cursors, 0, -1)
  vim.cmd("noh")
  LazyVim.cmp.actions.snippet_stop()
  return "<esc>"
end, { expr = true, desc = "Escape, clear hlsearch and extra cursors" })
