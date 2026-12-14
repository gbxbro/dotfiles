-- UI (craftzdog style): floating incline badges, minimalist bufferline, noice, lualine (no clock), and snacks

-- 1. Constants
local MODIFIED_ICON = "●"

-- Explorer windows inherit the editor background (transparent when enabled) with subtle borders
local EXPLORER_WHL = "NormalFloat:Normal,FloatBorder:WinSeparator,FloatTitle:Title,FloatFooter:Normal"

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
-- Absolute paths of file buffers with unsaved changes (terminals and scratch buffers excluded)
local function unsaved_files()
  local files = {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    local name = vim.api.nvim_buf_get_name(buf)
    if name ~= "" and vim.bo[buf].modified and vim.bo[buf].buftype == "" then
      files[#files + 1] = vim.fs.normalize(name)
    end
  end
  return files
end

-- True when `dir` is the nearest tree row for an unsaved file that has no row of its own
-- (collapsed folder, dotfile, or gitignored file such as `.env`)
local function folder_hides_unsaved(dir, files, picker)
  local shown -- paths that currently have a row, built lazily
  for _, file in ipairs(files) do
    if vim.startswith(file, dir .. "/") then
      if not shown then
        shown = {}
        for it in picker:iter() do
          if it.file then
            shown[it.file] = true
          end
        end
      end
      if not shown[file] then
        local parent = vim.fs.dirname(file)
        while parent ~= dir and not shown[parent] and #parent > #dir do
          parent = vim.fs.dirname(parent)
        end
        if parent == dir then
          return true
        end
      end
    end
  end
  return false
end

-- Explorer row: default file formatter + unsaved marker on the file, or on the folder hiding it
local function format_explorer_file(item, picker)
  local ret = require("snacks.picker.format").file(item, picker)
  if not item.file then
    return ret
  end
  local files = unsaved_files()
  local unsaved
  if item.dir then
    unsaved = folder_hides_unsaved(item.file, files, picker)
  else
    unsaved = vim.tbl_contains(files, item.file)
  end
  if unsaved then
    ret[#ret + 1] = { " " .. MODIFIED_ICON, "DiagnosticWarn", virtual = true }
  end
  return ret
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
    modified and { " " .. MODIFIED_ICON, group = "DiagnosticWarn" } or "",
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

-- 3. Autocmds: re-render explorer rows when a buffer gains or loses unsaved changes
vim.api.nvim_create_autocmd("OptionSet", {
  group = vim.api.nvim_create_augroup("user_explorer_unsaved", { clear = true }),
  pattern = "modified",
  callback = function()
    vim.schedule(function()
      for _, picker in ipairs(Snacks.picker.get({ source = "explorer" })) do
        picker.list:update({ force = true })
      end
    end)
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

      -- Unsaved marker after the filename (LazyVim's pretty_path follows the filetype icon)
      for i, component in ipairs(opts.sections.lualine_c or {}) do
        if type(component) == "table" and component[1] == "filetype" then
          opts.sections.lualine_c[i + 1] = { LazyVim.lualine.pretty_path({ modified_sign = " " .. MODIFIED_ICON }) }
          break
        end
      end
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
          explorer = {
            format = format_explorer_file,
            -- Snacks "sidebar" preset on the right. Widget `wo` is re-applied on every layout update,
            -- so the tree always inherits Normal (transparent when enabled) while real popups stay opaque.
            layout = {
              layout = {
                position = "right",
                width = 40,
                min_width = 40,
                height = 0,
                border = "none",
                box = "vertical",
                backdrop = false,
                {
                  win = "input",
                  height = 1,
                  border = true,
                  title = "{title} {live} {flags}",
                  title_pos = "center",
                  wo = { winhighlight = EXPLORER_WHL },
                },
                { win = "list", border = "none", wo = { winhighlight = EXPLORER_WHL } },
                { win = "preview", title = "{preview}", height = 0.4, border = "top" },
              },
            },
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
