-- ESP32 / Arduino: .ino files are C++. clangd reads the compile_commands.json that
-- `make lsp P=<project>` writes in the electronics repo.
vim.filetype.add({ extension = { ino = "cpp" } })

return {
  { "neovim/nvim-lspconfig", opts = { servers = { clangd = {} } } },
  { "nvim-treesitter/nvim-treesitter", opts = { ensure_installed = { "cpp" } } },
}
