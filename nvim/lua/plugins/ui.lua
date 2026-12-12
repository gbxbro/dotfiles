-- UI (craftzdog style): floating incline badges, minimalist bufferline, noice, lualine (no clock), and snacks

-- 1. Constants
local EXPLORER_BASE_WHL = table.concat({
  "Normal:Normal",
  "NormalNC:NormalNC",
  "NormalFloat:Normal",
  "FloatBorder:WinSeparator",
  "FloatTitle:Title",
  "FloatFooter:Normal",
  "WinBar:Normal",
  "WinBarNC:NormalNC",
  "EndOfBuffer:EndOfBuffer",
}, ",")

local EXPLORER_LIST_WHL = EXPLORER_BASE_WHL .. ",CursorLine:SnacksPickerListCursorLine"

local INCLINE_DIAGNOSTICS = {
  { severity = vim.diagnostic.severity.ERROR, icon = " ", group = "DiagnosticError" },
  { severity = vim.diagnostic.severity.WARN, icon = " ", group = "DiagnosticWarn" },
  { severity = vim.diagnostic.severity.INFO, icon = " ", group = "DiagnosticInfo" },
  { severity = vim.diagnostic.severity.HINT, icon = " ", group = "DiagnosticHint" },
}

local INCLINE_GIT_DIFF = {
  { key = "added", icon = " ", group = "GitSignsAdd" },
  { key = "changed", icon = " ", group = "GitSignsChange" },
  { key = "removed", icon = " ", group = "GitSignsDelete" },
}

-- 2. Helpers
local function apply_explorer_transparency(picker)
  if not picker or picker.closed or not picker.layout then
    return
  end

  local function apply_win(win, is_list)
    if win and win:valid() then
      local whl = is_list and EXPLORER_LIST_WHL or EXPLORER_BASE_WHL
      if win.opts and win.opts.wo then
        win.opts.wo.winhighlight = whl
      end
      vim.wo[win.win].winhighlight = whl
    end
  end

  for name, win in pairs(picker.layout.wins or {}) do
    apply_win(win, name == "list")
  end
  for _, win in pairs(picker.layout.box_wins or {}) do
    apply_win(win, false)
  end
end

local function refresh_explorer_transparency()
  local ok, snacks = pcall(require, "snacks")
  if not ok or not snacks.picker then
    return
  end
  for _, picker in ipairs(snacks.picker.get({ source = "explorer" })) do
    apply_explorer_transparency(picker)
  end
end

local function build_incline_diagnostics(buf)
  local label = {}
  for _, item in ipairs(INCLINE_DIAGNOSTICS) do
    local count = #vim.diagnostic.get(buf, { severity = item.severity })
    if count > 0 then
      table.insert(label, { item.icon .. count .. " ", group = item.group })
    end
  end
  if #label > 0 then
    table.insert(label, { "┊ ", group = "Comment" })
  end
  return label
end

local function build_incline_git_diff(buf)
  local signs = vim.b[buf].gitsigns_status_dict
  if not signs then
    return {}
  end

  local labels = {}
  for _, item in ipairs(INCLINE_GIT_DIFF) do
    if tonumber(signs[item.key]) and signs[item.key] > 0 then
      table.insert(labels, { item.icon .. signs[item.key] .. " ", group = item.group })
    end
  end
  if #labels > 0 then
    table.insert(labels, { "┊ ", group = "Comment" })
  end
  return labels
end

local function render_incline(props)
  local filename = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ":t")
  if filename == "" then
    filename = "[No Name]"
  end

  -- Filetype icon (supports mini.icons via nvim-web-devicons mock)
  local ft_icon, ft_color
  local ok_devicons, devicons = pcall(require, "nvim-web-devicons")
  if ok_devicons then
    ft_icon, ft_color = devicons.get_icon_color(filename)
  end

  local modified = vim.bo[props.buf].modified

  return {
    { " ", group = "NormalFloat" },
    { build_incline_diagnostics(props.buf) },
    { build_incline_git_diff(props.buf) },
    ft_icon and { ft_icon .. " ", guifg = ft_color } or "",
    { filename, gui = modified and "bold,italic" or "bold" },
    modified and { " ●", group = "DiagnosticWarn" } or "",
    { " ", group = "NormalFloat" },
  }
end

local function open_lazydocker()
  if vim.fn.executable("lazydocker") ~= 1 then
    vim.notify(
      "lazydocker is not installed. Run: brew install lazydocker",
      vim.log.levels.WARN,
      { title = "LazyDocker" }
    )
    return
  end

  Snacks.terminal("lazydocker", {
    cwd = LazyVim.root(),
    win = {
      style = "lazygit",
      title = " LazyDocker ",
      title_pos = "center",
    },
  })
end

-- 3. Autocmds: re-apply explorer transparency after resize, window creation, or colorscheme changes
vim.api.nvim_create_autocmd({ "VimResized", "BufWinEnter", "WinNew", "ColorScheme" }, {
  group = vim.api.nvim_create_augroup("user_snacks_explorer_transparency", { clear = true }),
  callback = function(ev)
    vim.schedule(refresh_explorer_transparency)
    if ev.event == "VimResized" or ev.event == "ColorScheme" then
      vim.defer_fn(refresh_explorer_transparency, 30)
    end
  end,
})

-- 4. Plugin Specs
return {
  -- 1. Incline: floating filename + git diff + diagnostics badge in each split
  {
    "b0o/incline.nvim",
    event = "BufReadPre",
    priority = 1200,
    opts = {
      window = {
        padding = 0,
        margin = { horizontal = 1, vertical = 0 },
      },
      hide = {
        cursorline = true,
      },
      render = render_incline,
    },
  },

  -- 2. Bufferline: auto-hides with a single buffer (H / L switch buffers)
  {
    "akinsho/bufferline.nvim",
    opts = {
      options = {
        mode = "buffers",
        always_show_bufferline = false,
        show_buffer_close_icons = false,
        show_close_icon = false,
        separator_style = "thin",
      },
    },
  },

  -- 3. Noice: rounded LSP doc borders and filter noisy empty hover notifications
  {
    "folke/noice.nvim",
    opts = function(_, opts)
      opts.routes = opts.routes or {}
      table.insert(opts.routes, {
        filter = {
          event = "notify",
          find = "No information available",
        },
        opts = { skip = true },
      })

      opts.presets = opts.presets or {}
      opts.presets.lsp_doc_border = true
      opts.presets.bottom_search = true
      opts.presets.command_palette = true
      opts.presets.long_message_to_split = true
      return opts
    end,
  },

  -- 4. Lualine: adapts to active colorscheme; clock removed (displayed in the top tmux status bar)
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      opts.options = opts.options or {}
      opts.options.theme = "auto"
      opts.options.component_separators = { left = "│", right = "│" }
      opts.options.section_separators = { left = "", right = "" }

      opts.sections = opts.sections or {}
      opts.sections.lualine_z = {}
      return opts
    end,
  },

  -- 5. Snacks: dashboard, notifier, transparent explorer, opaque LazyGit & LazyDocker floats
  {
    "folke/snacks.nvim",
    keys = {
      { "<leader>dd", open_lazydocker, desc = "LazyDocker" },
    },
    opts = {
      notifier = {
        timeout = 3000,
      },
      styles = {
        lazygit = {
          border = "rounded",
          backdrop = 60,
          wo = {
            winblend = 0,
            winhighlight = "Normal:NormalFloat,NormalNC:NormalFloat,FloatBorder:FloatBorder",
          },
        },
      },
      lazygit = {
        configure = false, -- keep ~/.config/lazygit/config.yml as the single source of truth
        env = {
          LG_CONFIG_FILE = vim.fn.expand("~/.config/lazygit/config.yml"),
        },
        win = {
          style = "lazygit",
        },
      },
      picker = {
        sources = {
          -- Keep the sidebar file tree transparent (inheriting Normal) while real popups stay opaque
          explorer = {
            on_show = apply_explorer_transparency,
          },
        },
        win = {
          -- <C-j>/<C-k> are already bound by default in Snacks picker; extend with Opt and Ctrl+Opt
          input = {
            keys = {
              ["<M-j>"] = { "list_down", mode = { "i", "n" } },
              ["<M-k>"] = { "list_up", mode = { "i", "n" } },
              ["<C-M-j>"] = { "list_down", mode = { "i", "n" } },
              ["<C-M-k>"] = { "list_up", mode = { "i", "n" } },
            },
          },
          list = {
            keys = {
              ["<M-j>"] = "list_down",
              ["<M-k>"] = "list_up",
              ["<C-M-j>"] = "list_down",
              ["<C-M-k>"] = "list_up",
            },
          },
        },
      },
      dashboard = {
        preset = {
          header = [[
  ███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗
  ████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║
  ██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║
  ██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║
  ██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║
  ╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝]],
        },
      },
    },
  },
}
