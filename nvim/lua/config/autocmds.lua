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

-- Review notes (<leader>ar): draw them in the buffers they belong to.
require("config.review").setup()

-- GitHub account for this repo (Snacks' PR and issue pickers, <leader>gp; gh run from nvim).
-- ~/.config/gh-accounts maps a repo owner to a gh account; with no file or no match, gh's active
-- account is used. The token goes into this nvim's environment only.
vim.system({ vim.fn.expand("~/.config/tmux/gh-for.sh"), "--account", vim.fn.getcwd() }, { text = true }, function(r)
  local account = vim.trim(r.stdout or "")
  if r.code ~= 0 or account == "" then return end
  vim.system({ "gh", "auth", "token", "--user", account }, { text = true }, function(t)
    local token = vim.trim(t.stdout or "")
    if t.code == 0 and token ~= "" then vim.schedule(function() vim.env.GH_TOKEN = token end) end
  end)
end)
