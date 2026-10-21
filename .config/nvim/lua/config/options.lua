-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

vim.g.snacks_animate = false
vim.g.autoformat = false

-- *.log always ft=log (beats content/path-based guesses like "messages")
vim.filetype.add({ pattern = { [".*%.log"] = { "log", { priority = math.huge } } } })
