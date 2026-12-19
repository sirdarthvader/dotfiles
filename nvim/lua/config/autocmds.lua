-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
pcall(vim.api.nvim_del_augroup_by_name, "lazyvim_wrap_spell")

-- Daily AI notes (~/notes/ai): each dictated prompt is one long line, so wrap them at word breaks.
-- Other markdown keeps wrap off (lazyvim_wrap_spell is removed above).
vim.api.nvim_create_autocmd("BufWinEnter", {
  group = vim.api.nvim_create_augroup("ai_notes_wrap", { clear = true }),
  pattern = vim.fn.expand("~/notes/ai") .. "/*.md",
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
  end,
})
