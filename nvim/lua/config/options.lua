-- Core Neovim options (loaded automatically before lazy.nvim startup)
-- Defaults: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Note: UTF-8 encoding and terminal undercurl are supported natively by Neovim.

local opt = vim.opt

-- 1. Picker
vim.g.lazyvim_picker = "telescope"

-- 2. File encoding & terminal title
opt.fileencoding = "utf-8"
opt.title = true

-- 3. Indentation (2 spaces by default; Go uses tabs via ftplugin)
opt.autoindent = true
opt.smartindent = true
opt.expandtab = true
opt.smarttab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.breakindent = true

-- 4. Editor & buffer behavior
opt.wrap = false -- toggle via <leader>uw
opt.scrolloff = 10 -- keep 10 context lines around the cursor
opt.backspace = { "start", "eol", "indent" }
opt.backup = false
opt.swapfile = false
opt.clipboard = "unnamedplus" -- share clipboard with macOS
opt.mouse = "a"
opt.formatoptions:append({ "r" }) -- continue comments on Enter

-- 5. Search
opt.hlsearch = true
opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "split" -- live preview for :%s substitutions in a split
opt.path:append({ "**" })
opt.wildignore:append({ "*/node_modules/*" })

-- 6. UI & windows
opt.showcmd = true
opt.cmdheight = 1
opt.laststatus = 3 -- global statusline shared across splits
opt.splitbelow = true
opt.splitright = true
opt.splitkeep = "cursor"
