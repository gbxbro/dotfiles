-- Search & navigation (craftzdog style): Telescope + File Browser, Flash, HSL colors, Git, Sessions, and which-key

-- 1. Helpers
local function telescope_nav_mappings(actions)
  return {
    ["<C-j>"] = actions.move_selection_next,
    ["<C-k>"] = actions.move_selection_previous,
    ["<M-j>"] = actions.move_selection_next,
    ["<M-k>"] = actions.move_selection_previous,
    ["<C-M-j>"] = actions.move_selection_next,
    ["<C-M-k>"] = actions.move_selection_previous,
  }
end

local function open_file_browser()
  local telescope = require("telescope")
  pcall(telescope.load_extension, "file_browser")

  local dir = vim.fn.expand("%:p:h")
  if dir == "" then
    dir = vim.uv.cwd()
  end

  telescope.extensions.file_browser.file_browser({
    path = dir,
    cwd = dir,
    respect_gitignore = false,
    hidden = true,
    grouped = true,
    previewer = false,
    initial_mode = "normal",
    layout_config = { height = 40 },
  })
end

local function hue_to_rgb(p, q, t)
  if t < 0 then
    t = t + 1
  end
  if t > 1 then
    t = t - 1
  end
  if t < 1 / 6 then
    return p + (q - p) * 6 * t
  end
  if t < 1 / 2 then
    return q
  end
  if t < 2 / 3 then
    return p + (q - p) * (2 / 3 - t) * 6
  end
  return p
end

local function hsl_to_hex(h, s, l)
  h, s, l = h / 360, s / 100, l / 100
  local r, g, b
  if s == 0 then
    r, g, b = l, l, l
  else
    local q = l < 0.5 and l * (1 + s) or l + s - l * s
    local p = 2 * l - q
    r = hue_to_rgb(p, q, h + 1 / 3)
    g = hue_to_rgb(p, q, h)
    b = hue_to_rgb(p, q, h - 1 / 3)
  end
  return string.format("#%02x%02x%02x", math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
end

local function strip_which_key_groups(spec, blocked)
  if type(spec) ~= "table" then
    return spec
  end
  local result = {}
  for k, v in pairs(spec) do
    if type(k) == "number" then
      if type(v) == "table" and blocked[v[1]] then
        -- Skip overridden proxy groups so Save / Quit trigger with zero delay
      elseif type(v) == "table" and type(v[1]) == "table" then
        table.insert(result, strip_which_key_groups(v, blocked))
      else
        table.insert(result, v)
      end
    else
      result[k] = v
    end
  end
  return result
end

-- 2. Plugin Specs
return {
  -- 1. Telescope + File Browser (;f, ;r, ;w, sf, \\, ;;, ;e, ;s, ;t)
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      {
        "nvim-telescope/telescope-file-browser.nvim",
        config = function()
          LazyVim.on_load("telescope.nvim", function()
            pcall(require("telescope").load_extension, "file_browser")
          end)
        end,
      },
    },
    keys = {
      {
        ";f",
        function()
          require("telescope.builtin").find_files({ no_ignore = false, hidden = true })
        end,
        desc = "Find Files (craftzdog)",
      },
      {
        ";r",
        function()
          require("telescope.builtin").live_grep({ additional_args = { "--hidden" } })
        end,
        desc = "Live Grep (craftzdog)",
      },
      {
        ";w",
        function()
          require("telescope.builtin").grep_string({ additional_args = { "--hidden" } })
        end,
        desc = "Grep Word Under Cursor",
      },
      {
        "\\\\",
        function()
          require("telescope.builtin").buffers()
        end,
        desc = "Open Buffers",
      },
      {
        ";t",
        function()
          require("telescope.builtin").help_tags()
        end,
        desc = "Help Tags",
      },
      {
        ";;",
        function()
          require("telescope.builtin").resume()
        end,
        desc = "Resume Last Search",
      },
      {
        ";e",
        function()
          require("telescope.builtin").diagnostics()
        end,
        desc = "Workspace Diagnostics",
      },
      {
        ";s",
        function()
          require("telescope.builtin").treesitter()
        end,
        desc = "Treesitter Symbols",
      },
      {
        "sf",
        open_file_browser,
        desc = "File Browser (current dir)",
      },
    },
    opts = function(_, opts)
      local actions = require("telescope.actions")
      local ok_fb, fb_actions = pcall(require, "telescope._extensions.file_browser.actions")
      local nav = telescope_nav_mappings(actions)

      opts.defaults = vim.tbl_deep_extend("force", opts.defaults or {}, {
        wrap_results = true,
        layout_strategy = "horizontal",
        layout_config = { prompt_position = "top" },
        sorting_strategy = "ascending",
        winblend = 0,
        file_ignore_patterns = { "^%.git/", "node_modules/" },
        mappings = {
          i = nav,
          n = vim.tbl_extend("force", { ["q"] = actions.close }, nav),
        },
      })

      opts.pickers = vim.tbl_deep_extend("force", opts.pickers or {}, {
        diagnostics = {
          theme = "ivy",
          initial_mode = "normal",
          layout_config = { preview_cutoff = 9999 },
        },
      })

      local fb_normal_mappings = {
        ["/"] = function()
          vim.cmd("startinsert")
        end,
        ["<C-u>"] = function(prompt_bufnr)
          for _ = 1, 10 do
            actions.move_selection_previous(prompt_bufnr)
          end
        end,
        ["<C-d>"] = function(prompt_bufnr)
          for _ = 1, 10 do
            actions.move_selection_next(prompt_bufnr)
          end
        end,
        ["<PageUp>"] = actions.preview_scrolling_up,
        ["<PageDown>"] = actions.preview_scrolling_down,
      }
      if ok_fb then
        fb_normal_mappings["N"] = fb_actions.create
        fb_normal_mappings["h"] = fb_actions.goto_parent_dir
      end

      opts.extensions = vim.tbl_deep_extend("force", opts.extensions or {}, {
        file_browser = {
          theme = "dropdown",
          hijack_netrw = true,
          mappings = { n = fb_normal_mappings },
        },
      })

      return opts
    end,
  },

  -- 2. Flash: unbind 's' (avoids conflict with ss/sv/sh/sj/sk/sl/sf) and move to <leader>j
  {
    "folke/flash.nvim",
    keys = {
      { "s", mode = { "n", "x", "o" }, false },
      {
        "<leader>j",
        mode = { "n", "x", "o" },
        function()
          require("flash").jump()
        end,
        desc = "Flash Jump",
      },
    },
  },

  -- 3. Mini.hipatterns: inline color preview (hex + Tailwind from extra + custom hsl() matcher)
  {
    "nvim-mini/mini.hipatterns",
    opts = function(_, opts)
      local hipatterns = require("mini.hipatterns")
      opts.highlighters = opts.highlighters or {}
      opts.highlighters.hsl_color = {
        pattern = "hsl%(%d+,? %d+%%?,? %d+%%?%)",
        group = function(_, match)
          local h, s, l = match:match("hsl%((%d+),? (%d+)%%?,? (%d+)%%?%)")
          h, s, l = tonumber(h), tonumber(s), tonumber(l)
          if not (h and s and l) then
            return nil
          end
          return hipatterns.compute_hex_color_group(hsl_to_hex(h, s, l), "bg")
        end,
      }
      return opts
    end,
  },

  -- 4. Gitsigns: toggle inline git blame via <leader>uB
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      current_line_blame = false,
      current_line_blame_opts = { delay = 300 },
    },
    keys = {
      {
        "<leader>uB",
        "<cmd>Gitsigns toggle_current_line_blame<cr>",
        desc = "Toggle Inline Git Blame",
      },
    },
  },

  -- 5. Grug-far: project-wide search and replace (<leader>sr)
  {
    "MagicDuck/grug-far.nvim",
    opts = {
      transient = true,
    },
  },

  -- 6. Persistence: move session keymaps from <leader>q* to <leader>S* so <leader>q fires instantly
  {
    "folke/persistence.nvim",
    keys = {
      { "<leader>qs", false },
      { "<leader>qS", false },
      { "<leader>ql", false },
      { "<leader>qd", false },
      {
        "<leader>Ss",
        function()
          require("persistence").load()
        end,
        desc = "Restore Session",
      },
      {
        "<leader>SS",
        function()
          require("persistence").select()
        end,
        desc = "Select Session",
      },
      {
        "<leader>Sl",
        function()
          require("persistence").load({ last = true })
        end,
        desc = "Restore Last Session",
      },
      {
        "<leader>Sd",
        function()
          require("persistence").stop()
        end,
        desc = "Don't Save Current Session",
      },
    },
  },

  -- 7. Which-key: single owner for custom groups and stripping <leader>w / <leader>q proxy delays
  {
    "folke/which-key.nvim",
    opts = function(_, opts)
      opts.spec = strip_which_key_groups(opts.spec or {}, {
        ["<leader>w"] = true,
        ["<leader>q"] = true,
      })

      vim.list_extend(opts.spec, {
        { "<leader>w", desc = "Save File", icon = "󰆓 " },
        { "<leader>W", desc = "Save All Files", icon = "󰆓 " },
        { "<leader>q", desc = "Quit / Close Window", icon = "󰗼 " },
        { "<leader>Q", desc = "Quit All", icon = "󰗼 " },
        { "<leader>S", group = "sessions", icon = " " },
        { "<leader>t", group = "themes", icon = " " },
        { "<leader>dd", desc = "LazyDocker", icon = " " },
      })

      return opts
    end,
  },
}
