-- Coding utilities: blink.cmp completion (Insert + Cmdline) and dial.nvim on +/-
-- Note: inc-rename.nvim (<leader>cr) is provided by lazyvim.plugins.extras.editor.inc-rename in lua/config/lazy.lua.

local function build_nav_keymap(preset, fallback, extra)
  local map = {
    preset = preset,
    ["<C-j>"] = { "select_next", fallback },
    ["<C-k>"] = { "select_prev", fallback },
    ["<M-j>"] = { "select_next", fallback },
    ["<M-k>"] = { "select_prev", fallback },
    ["<C-M-j>"] = { "select_next", fallback },
    ["<C-M-k>"] = { "select_prev", fallback },
  }
  return vim.tbl_extend("force", map, extra or {})
end

-- Dispatch dial.nvim increment/decrement across Normal and Visual modes (sequential = g+/g-)
local function dial(increment, sequential)
  local mode = vim.fn.mode(true)
  local is_visual = mode == "v" or mode == "V" or mode == "\22"
  local func = (increment and "inc" or "dec") .. (sequential and "_g" or "_") .. (is_visual and "visual" or "normal")
  local group = vim.g.dials_by_ft and vim.g.dials_by_ft[vim.bo.filetype] or "default"
  return require("dial.map")[func](group)
end

return {
  -- 1. Blink.cmp: rounded borders and unified Ctrl / Opt + j/k navigation
  {
    "saghen/blink.cmp",
    opts = {
      keymap = build_nav_keymap("enter", "fallback"),
      cmdline = {
        keymap = build_nav_keymap("cmdline", "fallback_to_mappings", {
          ["<Right>"] = false,
          ["<Left>"] = false,
        }),
      },
      completion = {
        ghost_text = {
          enabled = false, -- avoid overlapping LSP inlay hints
        },
        menu = {
          border = "rounded",
        },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 200,
          window = {
            border = "rounded",
          },
        },
      },
      signature = {
        enabled = true,
        window = {
          border = "rounded",
        },
      },
    },
  },

  -- 2. Dial.nvim: smart increment/decrement on + / - (freeing <C-a> for Select All)
  {
    "monaqa/dial.nvim",
    keys = {
      { "<C-a>", mode = { "n", "v" }, false },
      { "<C-x>", mode = { "n", "v" }, false },
      { "g<C-a>", mode = { "n", "v" }, false },
      { "g<C-x>", mode = { "n", "v" }, false },
      {
        "+",
        function()
          return dial(true)
        end,
        expr = true,
        mode = { "n", "v" },
        desc = "Increment (dial)",
      },
      {
        "-",
        function()
          return dial(false)
        end,
        expr = true,
        mode = { "n", "v" },
        desc = "Decrement (dial)",
      },
      {
        "g+",
        function()
          return dial(true, true)
        end,
        expr = true,
        mode = { "n", "v" },
        desc = "Increment g (dial)",
      },
      {
        "g-",
        function()
          return dial(false, true)
        end,
        expr = true,
        mode = { "n", "v" },
        desc = "Decrement g (dial)",
      },
    },
  },
}
