-- Colorschemes, favorite theme cycling, transparent editor background, and solid opaque floats

-- Global background transparency state (enabled by default, craftzdog style)
if vim.g.transparent_enabled == nil then
  vim.g.transparent_enabled = true
end

-- 1. Constants & Theme Adapters (single source of truth for startup opts and live toggling)
local DEFAULT_THEME = "tokyonight-night"

local FAVORITE_THEMES = {
  "tokyonight-night",
  "tokyonight-storm",
  "solarized-osaka",
  "catppuccin-mocha",
  "rose-pine-moon",
  "kanagawa",
  "gruvbox",
}

-- Main editor groups cleared when transparency is enabled (sidebar explorer is handled in ui.lua)
local TRANSPARENT_GROUPS = {
  "Normal",
  "NormalNC",
  "SignColumn",
  "EndOfBuffer",
  "FoldColumn",
}

-- Floating windows that must retain a solid opaque background (lazygit, lazydocker, Telescope, blink.cmp, etc.)
local OPAQUE_FLOAT_GROUPS = {
  "NormalFloat",
  "FloatBorder",
  "FloatTitle",
  "SnacksNormal",
  "SnacksNormalNC",
  "SnacksWinBar",
  "SnacksWinBarNC",
  "SnacksTitle",
  "SnacksFooter",
  "TelescopeNormal",
  "TelescopeBorder",
  "TelescopePromptNormal",
  "TelescopePromptBorder",
  "TelescopeResultsNormal",
  "TelescopeResultsBorder",
  "TelescopePreviewNormal",
  "TelescopePreviewBorder",
  "BlinkCmpMenu",
  "BlinkCmpMenuBorder",
  "BlinkCmpDoc",
  "BlinkCmpDocBorder",
  "WhichKeyFloat",
  "WhichKeyNormal",
  "LazyNormal",
  "MasonNormal",
  "NoicePopup",
  "NoicePopupBorder",
}

local THEME_ADAPTERS = {
  {
    pattern = "^tokyonight",
    module = "tokyonight",
    opts = function(transparent, name)
      return {
        style = name and name:match("^tokyonight%-(.+)$") or "night",
        transparent = transparent,
        styles = {
          sidebars = transparent and "transparent" or "dark",
          floats = "dark",
        },
      }
    end,
  },
  {
    pattern = "^solarized%-osaka",
    module = "solarized-osaka",
    opts = function(transparent)
      return {
        transparent = transparent,
        styles = {
          sidebars = transparent and "transparent" or "dark",
          floats = "dark",
        },
      }
    end,
  },
  {
    pattern = "^catppuccin",
    module = "catppuccin",
    opts = function(transparent)
      return { transparent_background = transparent }
    end,
  },
  {
    pattern = "^rose%-pine",
    module = "rose-pine",
    opts = function(transparent)
      return { styles = { transparency = transparent } }
    end,
  },
  {
    pattern = "^kanagawa",
    module = "kanagawa",
    opts = function(transparent)
      return { transparent = transparent }
    end,
  },
  {
    pattern = "^gruvbox",
    module = "gruvbox",
    opts = function(transparent)
      return { transparent_mode = transparent }
    end,
  },
}

-- 2. Highlight & Theme Helpers
local function find_adapter(name)
  for _, adapter in ipairs(THEME_ADAPTERS) do
    if name:match(adapter.pattern) then
      return adapter
    end
  end
  return nil
end

local function theme_opts(name, transparent)
  local adapter = find_adapter(name)
  return adapter and adapter.opts(transparent, name) or {}
end

local function reconfigure_theme(name, transparent)
  local adapter = find_adapter(name)
  if not adapter then
    return
  end
  local ok, mod = pcall(require, adapter.module)
  if ok then
    mod.setup(adapter.opts(transparent, name))
  end
end

local function resolve_float_bg()
  for _, name in ipairs({ "NormalFloat", "Pmenu", "StatusLine" }) do
    local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
    if ok and hl and hl.bg then
      return hl.bg
    end
  end
  return 0x16161e
end

local function ensure_opaque_floats()
  vim.o.winblend = 0
  vim.o.pumblend = 0

  local fallback_bg = resolve_float_bg()
  for _, group in ipairs(OPAQUE_FLOAT_GROUPS) do
    local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = group, link = false })
    if ok and type(hl) == "table" and next(hl) ~= nil then
      if not hl.bg then
        hl.bg = fallback_bg
        pcall(vim.api.nvim_set_hl, 0, group, hl)
      end
    else
      pcall(vim.api.nvim_set_hl, 0, group, { bg = fallback_bg })
    end
  end
end

local function apply_transparent_highlights()
  if vim.g.transparent_enabled then
    for _, group in ipairs(TRANSPARENT_GROUPS) do
      local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = group, link = false })
      if ok then
        hl.bg = nil
        hl.ctermbg = nil
        pcall(vim.api.nvim_set_hl, 0, group, hl)
      else
        pcall(vim.api.nvim_set_hl, 0, group, { bg = "NONE", ctermbg = "NONE" })
      end
    end
  end
  ensure_opaque_floats()
end

local function set_theme(name)
  reconfigure_theme(name, vim.g.transparent_enabled)
  -- The ColorScheme autocmd below applies transparent highlights and opaque floats automatically
  return pcall(vim.cmd.colorscheme, name)
end

local function cycle_theme(step)
  local current = vim.g.colors_name or FAVORITE_THEMES[1]
  local idx = 1
  for i, theme in ipairs(FAVORITE_THEMES) do
    if theme == current then
      idx = i
      break
    end
  end
  local target = FAVORITE_THEMES[((idx - 1 + step) % #FAVORITE_THEMES) + 1]
  if set_theme(target) then
    local mode = vim.g.transparent_enabled and "transparent" or "opaque"
    vim.notify("Theme: " .. target .. " (" .. mode .. ")", vim.log.levels.INFO, { title = "Colorscheme" })
  end
end

local function toggle_transparency()
  vim.g.transparent_enabled = not vim.g.transparent_enabled
  set_theme(vim.g.colors_name or DEFAULT_THEME)
  local state = vim.g.transparent_enabled and "ON (transparent)" or "OFF (opaque)"
  vim.notify("Transparency: " .. state, vim.log.levels.INFO, { title = "Colorscheme" })
end

-- 3. Autocmds: keep transparency and opaque floats consistent after any :colorscheme or picker change
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("user_theme_transparency", { clear = true }),
  callback = apply_transparent_highlights,
})

-- 4. Plugin Specs
return {
  -- 1. Default theme: Tokyo Night (transparent editor/sidebars, opaque floats)
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = theme_opts(DEFAULT_THEME, true),
  },

  -- 2. Craftzdog signature theme: Solarized Osaka
  {
    "craftzdog/solarized-osaka.nvim",
    lazy = false,
    priority = 900,
    opts = theme_opts("solarized-osaka", true),
  },

  -- 3. Catppuccin
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    opts = theme_opts("catppuccin-mocha", true),
  },

  -- 4. Rose Pine
  {
    "rose-pine/neovim",
    name = "rose-pine",
    lazy = false,
    opts = theme_opts("rose-pine-moon", true),
  },

  -- 5. Kanagawa
  {
    "rebelot/kanagawa.nvim",
    lazy = false,
    opts = theme_opts("kanagawa", true),
  },

  -- 6. Gruvbox
  {
    "ellisonleao/gruvbox.nvim",
    lazy = false,
    opts = theme_opts("gruvbox", true),
  },

  -- 7. LazyVim startup theme & theme-switching keymaps (<leader>t group registered in editor.lua)
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = DEFAULT_THEME,
    },
    keys = {
      {
        "<leader>th",
        function()
          require("telescope.builtin").colorscheme({ enable_preview = true })
        end,
        desc = "Theme Picker (Live Preview)",
      },
      {
        "<leader>tn",
        function()
          cycle_theme(1)
        end,
        desc = "Next Favorite Theme",
      },
      {
        "<leader>tp",
        function()
          cycle_theme(-1)
        end,
        desc = "Previous Favorite Theme",
      },
      {
        "<leader>uT",
        toggle_transparency,
        desc = "Toggle Background Transparency",
      },
    },
  },
}
