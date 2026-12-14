-- Core keymaps (loaded automatically on the VeryLazy event)
-- Defaults: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Hybrid style: LazyVim defaults (<Space> leader) + ergonomic craftzdog shortcuts

local function map(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { silent = true, desc = desc })
end

-- Move to the split in `dir`, or to the tmux pane beyond the edge. Floats anchored to a split
-- (the Snacks explorer sidebar) move relative to that split, so the sidebar acts like a regular window.
local function smart_win_move(dir, tmux_flag)
  local win = vim.api.nvim_get_current_win()
  local cfg = vim.api.nvim_win_get_config(win)
  if cfg.relative == "win" and vim.api.nvim_win_get_config(cfg.win).relative == "" then
    win = cfg.win
  end
  local target = vim.api.nvim_win_call(win, function()
    return vim.fn.win_getid(vim.fn.winnr(dir))
  end)
  if target ~= win then
    vim.api.nvim_set_current_win(target)
  elseif vim.env.TMUX and vim.api.nvim_win_get_config(win).relative == "" then
    vim.system({ "tmux", "select-pane", "-" .. tmux_flag })
  end
end

-- 1. Editing basics (+ and - are owned by dial.nvim in lua/plugins/coding.lua)
map("n", "x", '"_x', "Delete char without yank")
map("n", "<C-a>", "gg<S-v>G", "Select all")

-- 2. Instant Save & Quit (remove conflicting LazyVim <leader>w* and <leader>qq defaults)
for _, lhs in ipairs({ "<leader>w", "<leader>wd", "<leader>w-", "<leader>w|", "<leader>wm", "<leader>qq" }) do
  pcall(vim.keymap.del, "n", lhs)
end

map("n", "<leader>w", "<cmd>w<cr>", "Save File")
map("n", "<leader>W", "<cmd>wa<cr>", "Save All Files")
map("n", "<leader>q", "<cmd>q<cr>", "Quit / Close Window")
map("n", "<leader>Q", "<cmd>qa<cr>", "Quit All")

-- 3. Tabs (craftzdog style; buffers stay on H / L)
map("n", "te", "<cmd>tabedit<cr>", "New tab")
map("n", "tw", "<cmd>tabclose<cr>", "Close tab")
map("n", "<Tab>", "<cmd>tabnext<cr>", "Next tab")
map("n", "<S-Tab>", "<cmd>tabprev<cr>", "Previous tab")

-- 4. Splits, windows & resizing (craftzdog style)
map("n", "ss", "<cmd>split<cr>", "Horizontal split")
map("n", "sv", "<cmd>vsplit<cr>", "Vertical split")

map("n", "sh", "<C-w>h", "Go to left window")
map("n", "sj", "<C-w>j", "Go to lower window")
map("n", "sk", "<C-w>k", "Go to upper window")
map("n", "sl", "<C-w>l", "Go to right window")

map("n", "<C-w><left>", "<C-w><", "Decrease window width")
map("n", "<C-w><right>", "<C-w>>", "Increase window width")
map("n", "<C-w><up>", "<C-w>+", "Increase window height")
map("n", "<C-w><down>", "<C-w>-", "Decrease window height")

-- 5. Seamless navigation across Neovim splits and tmux panes
map("n", "<C-h>", function()
  smart_win_move("h", "L")
end, "Go to left window / tmux pane")
map("n", "<C-j>", function()
  smart_win_move("j", "D")
end, "Go to lower window / tmux pane")
map("n", "<C-k>", function()
  smart_win_move("k", "U")
end, "Go to upper window / tmux pane")
map("n", "<C-l>", function()
  smart_win_move("l", "R")
end, "Go to right window / tmux pane")

-- 6. Cmdline (:) and search (/) history navigation via Ctrl / Opt + j/k
for _, lhs in ipairs({ "<C-j>", "<M-j>", "<C-M-j>" }) do
  vim.keymap.set("c", lhs, "<Down>", { desc = "Cmdline / Search Next" })
end
for _, lhs in ipairs({ "<C-k>", "<M-k>", "<C-M-k>" }) do
  vim.keymap.set("c", lhs, "<Up>", { desc = "Cmdline / Search Prev" })
end
