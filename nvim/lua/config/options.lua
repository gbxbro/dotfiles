-- Options are automatically loaded before lazy.nvim startup
-- Default options: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua

-- Use Telescope as the primary LazyVim picker (craftzdog style)
vim.g.lazyvim_picker = "telescope"

local opt = vim.opt

-- Encoding and terminal window title
vim.scriptencoding = "utf-8"
opt.encoding = "utf-8"
opt.fileencoding = "utf-8"
opt.title = true

-- Indentation (2 spaces by default; Go automatically uses tabs via ftplugin)
opt.autoindent = true
opt.smartindent = true
opt.expandtab = true
opt.smarttab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.breakindent = true

-- Editor and buffer behavior
opt.wrap = false -- disable line wrapping (toggle: <leader>uw)
opt.scrolloff = 10 -- keep 10 context lines around the cursor
opt.backspace = { "start", "eol", "indent" }
opt.backup = false
opt.swapfile = false
opt.clipboard = "unnamedplus" -- share clipboard with macOS
opt.mouse = "a"
opt.formatoptions:append({ "r" }) -- continue comments on Enter

-- Search
opt.hlsearch = true
opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "split" -- live preview for :%s substitutions in a split
opt.path:append({ "**" })
opt.wildignore:append({ "*/node_modules/*" })

-- UI and windows
opt.showcmd = true
opt.cmdheight = 1
opt.laststatus = 3 -- global statusline shared across splits
opt.splitbelow = true
opt.splitright = true
opt.splitkeep = "cursor"

-- Undercurl support in modern terminals
vim.cmd([[let &t_Cs = "\e[4:3m"]])
vim.cmd([[let &t_Ce = "\e[4:0m"]])
