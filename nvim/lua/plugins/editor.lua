-- Search & navigation (craftzdog style): Telescope + File Browser, Flash, HSL colors, Git, and which-key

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
      -- Find project files (respects .gitignore, includes hidden files like .env)
      {
        ";f",
        function()
          require("telescope.builtin").find_files({
            no_ignore = false,
            hidden = true,
          })
        end,
        desc = "Find Files (craftzdog)",
      },
      -- Full-text search across the project via ripgrep (includes hidden files)
      {
        ";r",
        function()
          require("telescope.builtin").live_grep({
            additional_args = { "--hidden" },
          })
        end,
        desc = "Live Grep (craftzdog)",
      },
      -- Search word under cursor across the project
      {
        ";w",
        function()
          require("telescope.builtin").grep_string({
            additional_args = { "--hidden" },
          })
        end,
        desc = "Grep Word Under Cursor",
      },
      -- List open buffers
      {
        "\\\\",
        function()
          require("telescope.builtin").buffers()
        end,
        desc = "Open Buffers",
      },
      -- Search Neovim documentation (:help)
      {
        ";t",
        function()
          require("telescope.builtin").help_tags()
        end,
        desc = "Help Tags",
      },
      -- Resume last Telescope picker
      {
        ";;",
        function()
          require("telescope.builtin").resume()
        end,
        desc = "Resume Last Search",
      },
      -- Workspace diagnostics (errors and warnings)
      {
        ";e",
        function()
          require("telescope.builtin").diagnostics()
        end,
        desc = "Workspace Diagnostics",
      },
      -- Treesitter symbols in the current buffer
      {
        ";s",
        function()
          require("telescope.builtin").treesitter()
        end,
        desc = "Treesitter Symbols",
      },
      -- File browser rooted at the current buffer's directory (craftzdog style)
      {
        "sf",
        function()
          local telescope = require("telescope")
          pcall(telescope.load_extension, "file_browser")

          local function telescope_buffer_dir()
            return vim.fn.expand("%:p:h")
          end

          telescope.extensions.file_browser.file_browser({
            path = "%:p:h",
            cwd = telescope_buffer_dir(),
            respect_gitignore = false,
            hidden = true,
            grouped = true,
            previewer = false,
            initial_mode = "normal",
            layout_config = { height = 40 },
          })
        end,
        desc = "File Browser (current dir)",
      },
    },
    opts = function(_, opts)
      local actions = require("telescope.actions")
      local ok_fb, fb_actions = pcall(require, "telescope._extensions.file_browser.actions")

      opts.defaults = vim.tbl_deep_extend("force", opts.defaults or {}, {
        wrap_results = true,
        layout_strategy = "horizontal",
        layout_config = { prompt_position = "top" },
        sorting_strategy = "ascending",
        winblend = 0,
        file_ignore_patterns = { "^%.git/", "node_modules/" },
        mappings = {
          i = {
            ["<C-j>"] = actions.move_selection_next,
            ["<C-k>"] = actions.move_selection_previous,
            ["<M-j>"] = actions.move_selection_next,
            ["<M-k>"] = actions.move_selection_previous,
            ["<C-M-j>"] = actions.move_selection_next,
            ["<C-M-k>"] = actions.move_selection_previous,
          },
          n = {
            ["q"] = actions.close,
            ["<C-j>"] = actions.move_selection_next,
            ["<C-k>"] = actions.move_selection_previous,
            ["<M-j>"] = actions.move_selection_next,
            ["<M-k>"] = actions.move_selection_previous,
            ["<C-M-j>"] = actions.move_selection_next,
            ["<C-M-k>"] = actions.move_selection_previous,
          },
        },
      })

      opts.pickers = vim.tbl_deep_extend("force", opts.pickers or {}, {
        diagnostics = {
          theme = "ivy",
          initial_mode = "normal",
          layout_config = {
            preview_cutoff = 9999,
          },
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
          mappings = {
            ["n"] = fb_normal_mappings,
          },
        },
      })

      return opts
    end,
  },

  -- 2. Flash: unbind 's' (avoids conflict with ss/sv/sh/sj/sk/sl/sf) and bind to <leader>j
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

  -- 3. Inline color highlighting (hex + Tailwind from extra + custom hsl() matcher)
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
          -- Convert HSL to HEX
          h, s, l = h / 360, s / 100, l / 100
          local function hue2rgb(p, q, t)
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
          local r, g, b
          if s == 0 then
            r, g, b = l, l, l
          else
            local q = l < 0.5 and l * (1 + s) or l + s - l * s
            local p = 2 * l - q
            r = hue2rgb(p, q, h + 1 / 3)
            g = hue2rgb(p, q, h)
            b = hue2rgb(p, q, h - 1 / 3)
          end
          local hex = string.format("#%02x%02x%02x", math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
          return hipatterns.compute_hex_color_group(hex, "bg")
        end,
      }
      return opts
    end,
  },

  -- 4. Gitsigns: quick toggle for inline git blame (<leader>uB)
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      current_line_blame = false,
      current_line_blame_opts = {
        delay = 300,
      },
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

  -- 6. Persistence: move session keymaps from <leader>q* to <leader>S* so <leader>q triggers immediately
  {
    "folke/persistence.nvim",
    keys = {
      { "<leader>qs", false },
      { "<leader>qS", false },
      { "<leader>ql", false },
      { "<leader>qd", false },
      { "<leader>Ss", function() require("persistence").load() end, desc = "Restore Session" },
      { "<leader>SS", function() require("persistence").select() end, desc = "Select Session" },
      { "<leader>Sl", function() require("persistence").load({ last = true }) end, desc = "Restore Last Session" },
      { "<leader>Sd", function() require("persistence").stop() end, desc = "Don't Save Current Session" },
    },
  },

  -- 7. Which-key: strip default <leader>w and <leader>q proxy groups so Save / Quit fire with zero delay
  {
    "folke/which-key.nvim",
    opts = function(_, opts)
      local function strip_wq(spec)
        if type(spec) ~= "table" then
          return spec
        end
        local res = {}
        for k, v in pairs(spec) do
          if type(k) == "number" then
            if type(v) == "table" and (v[1] == "<leader>w" or v[1] == "<leader>q") then
              -- Skip default windows/quit proxy groups
            elseif type(v) == "table" and type(v[1]) == "table" then
              table.insert(res, strip_wq(v))
            else
              table.insert(res, v)
            end
          else
            res[k] = v
          end
        end
        return res
      end

      opts.spec = strip_wq(opts.spec or {})
      vim.list_extend(opts.spec, {
        { "<leader>w", desc = "Save File", icon = "󰆓 " },
        { "<leader>W", desc = "Save All Files", icon = "󰆓 " },
        { "<leader>q", desc = "Quit / Close Window", icon = "󰗼 " },
        { "<leader>Q", desc = "Quit All", icon = "󰗼 " },
        { "<leader>S", group = "sessions", icon = " " },
        { "<leader>dd", desc = "LazyDocker", icon = " " },
      })
    end,
  },
}
