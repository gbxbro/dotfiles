-- Core buffer & editor autocmds (loaded automatically on the VeryLazy event)
-- Defaults: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua

local function augroup(name)
  return vim.api.nvim_create_augroup("user_" .. name, { clear = true })
end

-- 1. Disable paste mode automatically when leaving Insert mode (craftzdog style)
vim.api.nvim_create_autocmd("InsertLeave", {
  group = augroup("nopaste_on_insert_leave"),
  pattern = "*",
  callback = function()
    vim.o.paste = false
  end,
})

-- 2. Keep quotes visible in JSON and markup visible in Markdown
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("no_conceal_json_markdown"),
  pattern = { "json", "jsonc", "markdown" },
  callback = function()
    vim.opt_local.conceallevel = 0
  end,
})
