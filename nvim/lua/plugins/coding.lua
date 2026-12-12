-- Coding utilities: blink.cmp completion, inc-rename live symbol rename, and dial.nvim on +/-

local function dial(increment, g)
  local mode = vim.fn.mode(true)
  local is_visual = mode == "v" or mode == "V" or mode == "\22"
  local func = (increment and "inc" or "dec") .. (g and "_g" or "_") .. (is_visual and "visual" or "normal")
  local group = vim.g.dials_by_ft and vim.g.dials_by_ft[vim.bo.filetype] or "default"
  return require("dial.map")[func](group)
end

return {
  -- 1. Blink.cmp: rounded borders and Ctrl / Opt + j/k navigation in Insert & Cmdline menus
  {
    "saghen/blink.cmp",
    opts = {
      keymap = {
        preset = "enter",
        ["<C-j>"] = { "select_next", "fallback" },
        ["<C-k>"] = { "select_prev", "fallback" },
        ["<M-j>"] = { "select_next", "fallback" },
        ["<M-k>"] = { "select_prev", "fallback" },
        ["<C-M-j>"] = { "select_next", "fallback" },
        ["<C-M-k>"] = { "select_prev", "fallback" },
      },
      cmdline = {
        keymap = {
          preset = "cmdline",
          ["<Right>"] = false,
          ["<Left>"] = false,
          ["<C-j>"] = { "select_next", "fallback_to_mappings" },
          ["<C-k>"] = { "select_prev", "fallback_to_mappings" },
          ["<M-j>"] = { "select_next", "fallback_to_mappings" },
          ["<M-k>"] = { "select_prev", "fallback_to_mappings" },
          ["<C-M-j>"] = { "select_next", "fallback_to_mappings" },
          ["<C-M-k>"] = { "select_prev", "fallback_to_mappings" },
        },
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

  -- 2. Inc-rename: live inline symbol renaming (<leader>cr from LazyVim extra)
  {
    "smjonas/inc-rename.nvim",
    cmd = "IncRename",
    opts = {},
  },

  -- 3. Dial.nvim: smart increment/decrement on + and - (freeing <C-a> for Select All)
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
