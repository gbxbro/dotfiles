-- UI (craftzdog style): floating incline badges, clean bufferline, noice, lualine, and snacks

local explorer_base_whl =
  "Normal:Normal,NormalNC:NormalNC,NormalFloat:Normal,FloatBorder:WinSeparator,FloatTitle:Title,FloatFooter:Normal,WinBar:Normal,WinBarNC:NormalNC,EndOfBuffer:EndOfBuffer"
local explorer_list_whl = explorer_base_whl .. ",CursorLine:SnacksPickerListCursorLine"

local function apply_explorer_transparency(picker)
  if not picker or picker.closed or not picker.layout then
    return
  end

  local function apply_win(win, is_list)
    if win and win:valid() then
      local whl = is_list and explorer_list_whl or explorer_base_whl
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

-- Re-apply explorer transparency after VimResized / set_layout / theme switches
vim.api.nvim_create_autocmd({ "VimResized", "BufWinEnter", "WinNew", "ColorScheme" }, {
  group = vim.api.nvim_create_augroup("user_snacks_explorer_transparency", { clear = true }),
  callback = function(ev)
    vim.schedule(refresh_explorer_transparency)
    if ev.event == "VimResized" or ev.event == "ColorScheme" then
      vim.defer_fn(refresh_explorer_transparency, 30)
    end
  end,
})

return {
  -- 1. Floating filename + git diff + diagnostics badge in the top-right corner of each split
  {
    "b0o/incline.nvim",
    event = "BufReadPre",
    priority = 1200,
    config = function()
      require("incline").setup({
        window = {
          padding = 0,
          margin = { horizontal = 1, vertical = 0 },
        },
        hide = {
          cursorline = true,
        },
        render = function(props)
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

          -- Compact LSP diagnostics counter for the current buffer
          local function get_diagnostic_label()
            local items = {
              { severity = vim.diagnostic.severity.ERROR, icon = " ", group = "DiagnosticError" },
              { severity = vim.diagnostic.severity.WARN, icon = " ", group = "DiagnosticWarn" },
              { severity = vim.diagnostic.severity.INFO, icon = " ", group = "DiagnosticInfo" },
              { severity = vim.diagnostic.severity.HINT, icon = " ", group = "DiagnosticHint" },
            }
            local label = {}
            for _, item in ipairs(items) do
              local n = #vim.diagnostic.get(props.buf, { severity = item.severity })
              if n > 0 then
                table.insert(label, { item.icon .. n .. " ", group = item.group })
              end
            end
            if #label > 0 then
              table.insert(label, { "┊ ", group = "Comment" })
            end
            return label
          end

          -- Compact git diff counter for the current buffer
          local function get_git_diff()
            local items = {
              { key = "added", icon = " ", group = "GitSignsAdd" },
              { key = "changed", icon = " ", group = "GitSignsChange" },
              { key = "removed", icon = " ", group = "GitSignsDelete" },
            }
            local signs = vim.b[props.buf].gitsigns_status_dict
            local labels = {}
            if signs == nil then
              return labels
            end
            for _, item in ipairs(items) do
              if tonumber(signs[item.key]) and signs[item.key] > 0 then
                table.insert(labels, { item.icon .. signs[item.key] .. " ", group = item.group })
              end
            end
            if #labels > 0 then
              table.insert(labels, { "┊ ", group = "Comment" })
            end
            return labels
          end

          return {
            { " ", group = "NormalFloat" },
            { get_diagnostic_label() },
            { get_git_diff() },
            ft_icon and { ft_icon .. " ", guifg = ft_color } or "",
            { filename, gui = modified and "bold,italic" or "bold" },
            modified and { " ●", group = "DiagnosticWarn" } or "",
            { " ", group = "NormalFloat" },
          }
        end,
      })
    end,
  },

  -- 2. Minimalist Bufferline (auto-hides with a single buffer; H / L switch buffers)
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
    end,
  },

  -- 4. Lualine: automatically adapts to the active colorscheme
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      opts.options = opts.options or {}
      opts.options.theme = "auto"
      opts.options.component_separators = { left = "│", right = "│" }
      opts.options.section_separators = { left = "", right = "" }
    end,
  },

  -- 5. Snacks: dashboard, notifier, transparent explorer, opaque LazyGit & LazyDocker floats
  {
    "folke/snacks.nvim",
    keys = {
      {
        "<leader>dd",
        function()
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
        end,
        desc = "LazyDocker",
      },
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
        configure = false, -- use ~/.config/lazygit/config.yml directly without overwriting theme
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
            on_show = function(picker)
              apply_explorer_transparency(picker)
            end,
          },
        },
        win = {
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
