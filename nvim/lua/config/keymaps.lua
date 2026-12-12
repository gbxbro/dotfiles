-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Hybrid style: LazyVim defaults (<Space> leader) + ergonomic craftzdog keymaps

local keymap = vim.keymap
local opts = { noremap = true, silent = true }

-- Delete character without polluting the yank register
keymap.set("n", "x", '"_x', { noremap = true, silent = true, desc = "Delete char without yank" })

-- Increment / decrement numbers (extended by dial.nvim for booleans/dates/etc.)
keymap.set("n", "+", "<C-a>", { noremap = true, silent = true, desc = "Increment" })
keymap.set("n", "-", "<C-x>", { noremap = true, silent = true, desc = "Decrement" })

-- Select entire file
keymap.set("n", "<C-a>", "gg<S-v>G", { noremap = true, silent = true, desc = "Select all" })

-- Tabs (craftzdog style; buffers stay on H / L)
keymap.set("n", "te", ":tabedit<Return>", { noremap = true, silent = true, desc = "New tab" })
keymap.set("n", "tw", ":tabclose<Return>", { noremap = true, silent = true, desc = "Close tab" })
keymap.set("n", "<Tab>", ":tabnext<Return>", { noremap = true, silent = true, desc = "Next tab" })
keymap.set("n", "<S-Tab>", ":tabprev<Return>", { noremap = true, silent = true, desc = "Prev tab" })

-- Splits (craftzdog style)
keymap.set("n", "ss", ":split<Return>", { noremap = true, silent = true, desc = "Horizontal split" })
keymap.set("n", "sv", ":vsplit<Return>", { noremap = true, silent = true, desc = "Vertical split" })

-- Window navigation (craftzdog s* shortcuts in addition to Ctrl+h/j/k/l)
keymap.set("n", "sh", "<C-w>h", { noremap = true, silent = true, desc = "Go to left window" })
keymap.set("n", "sk", "<C-w>k", { noremap = true, silent = true, desc = "Go to upper window" })
keymap.set("n", "sj", "<C-w>j", { noremap = true, silent = true, desc = "Go to lower window" })
keymap.set("n", "sl", "<C-w>l", { noremap = true, silent = true, desc = "Go to right window" })

-- Seamless navigation across Neovim splits and tmux panes (Normal mode)
local function smart_win_move(dir, tmux_flag)
  local cur = vim.api.nvim_get_current_win()
  vim.cmd("wincmd " .. dir)
  if
    vim.api.nvim_get_current_win() == cur
    and vim.env.TMUX
    and vim.api.nvim_win_get_config(cur).relative == ""
  then
    vim.fn.system({ "tmux", "select-pane", "-" .. tmux_flag })
  end
end

keymap.set("n", "<C-h>", function() smart_win_move("h", "L") end, { noremap = true, silent = true, desc = "Go to left window / tmux pane" })
keymap.set("n", "<C-j>", function() smart_win_move("j", "D") end, { noremap = true, silent = true, desc = "Go to lower window / tmux pane" })
keymap.set("n", "<C-k>", function() smart_win_move("k", "U") end, { noremap = true, silent = true, desc = "Go to upper window / tmux pane" })
keymap.set("n", "<C-l>", function() smart_win_move("l", "R") end, { noremap = true, silent = true, desc = "Go to right window / tmux pane" })

-- Cmdline (:) and search (/) history navigation via Ctrl / Opt + j/k
for _, lhs in ipairs({ "<C-j>", "<M-j>", "<C-M-j>" }) do
  keymap.set("c", lhs, "<Down>", { desc = "Cmdline / Search Next" })
end
for _, lhs in ipairs({ "<C-k>", "<M-k>", "<C-M-k>" }) do
  keymap.set("c", lhs, "<Up>", { desc = "Cmdline / Search Prev" })
end

-- Resize splits (craftzdog style)
keymap.set("n", "<C-w><left>", "<C-w><", opts)
keymap.set("n", "<C-w><right>", "<C-w>>", opts)
keymap.set("n", "<C-w><up>", "<C-w>+", opts)
keymap.set("n", "<C-w><down>", "<C-w>-", opts)

-- Instant Save / Quit (remove conflicting LazyVim <leader>w* and <leader>qq defaults)
for _, lhs in ipairs({ "<leader>w", "<leader>wd", "<leader>w-", "<leader>w|", "<leader>wm", "<leader>qq" }) do
  pcall(keymap.del, "n", lhs)
end
keymap.set("n", "<leader>w", "<cmd>w<cr>", { noremap = true, silent = true, desc = "Save File" })
keymap.set("n", "<leader>W", "<cmd>wa<cr>", { noremap = true, silent = true, desc = "Save All Files" })
keymap.set("n", "<leader>q", "<cmd>q<cr>", { noremap = true, silent = true, desc = "Quit / Close Window" })
keymap.set("n", "<leader>Q", "<cmd>qa<cr>", { noremap = true, silent = true, desc = "Quit All" })
