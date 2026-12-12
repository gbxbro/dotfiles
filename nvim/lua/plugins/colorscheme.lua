-- Colorschemes, quick theme cycling, transparent editor background, and opaque floating windows

-- Global background transparency state (enabled by default, craftzdog style)
if vim.g.transparent_enabled == nil then
  vim.g.transparent_enabled = true
end

-- Curated favorite themes cycled via <leader>tn / <leader>tp
local favorite_themes = {
  "tokyonight-night",
  "tokyonight-storm",
  "solarized-osaka",
  "catppuccin-mocha",
  "rose-pine-moon",
  "kanagawa",
  "gruvbox",
}

-- Main editor and sidebar groups made transparent when transparency is enabled (floats stay opaque)
local transparent_groups = {
  "Normal",
  "NormalNC",
  "SignColumn",
  "EndOfBuffer",
  "FoldColumn",
  "NeoTreeNormal",
  "NeoTreeNormalNC",
}

-- Floating windows that must retain a solid opaque background (lazygit, lazydocker, Telescope, blink.cmp, etc.)
local opaque_float_groups = {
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
  for _, group in ipairs(opaque_float_groups) do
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
    for _, group in ipairs(transparent_groups) do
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

-- Reconfigure native theme transparency before loading a colorscheme
local function reconfigure_theme(name, transparent)
  if name:match("^tokyonight") then
    local ok, mod = pcall(require, "tokyonight")
    if ok then
      mod.setup({
        style = name:match("^tokyonight%-(.+)$") or "night",
        transparent = transparent,
        styles = {
          sidebars = transparent and "transparent" or "dark",
          floats = "dark",
        },
      })
    end
  elseif name:match("^solarized%-osaka") then
    local ok, mod = pcall(require, "solarized-osaka")
    if ok then
      mod.setup({
        transparent = transparent,
        styles = {
          sidebars = transparent and "transparent" or "dark",
          floats = "dark",
        },
      })
    end
  elseif name:match("^catppuccin") then
    local ok, mod = pcall(require, "catppuccin")
    if ok then
      mod.setup({
        transparent_background = transparent,
      })
    end
  elseif name:match("^rose%-pine") then
    local ok, mod = pcall(require, "rose-pine")
    if ok then
      mod.setup({
        styles = {
          transparency = transparent,
        },
      })
    end
  elseif name:match("^kanagawa") then
    local ok, mod = pcall(require, "kanagawa")
    if ok then
      mod.setup({
        transparent = transparent,
      })
    end
  elseif name:match("^gruvbox") then
    local ok, mod = pcall(require, "gruvbox")
    if ok then
      mod.setup({
        transparent_mode = transparent,
      })
    end
  end
end

local function set_theme(name)
  reconfigure_theme(name, vim.g.transparent_enabled)
  local ok = pcall(vim.cmd.colorscheme, name)
  if ok then
    apply_transparent_highlights()
  end
  return ok
end

local function cycle_theme(step)
  local current = vim.g.colors_name or favorite_themes[1]
  local idx = 1
  for i, theme in ipairs(favorite_themes) do
    if theme == current then
      idx = i
      break
    end
  end
  local next_idx = ((idx - 1 + step) % #favorite_themes) + 1
  local target = favorite_themes[next_idx]
  if set_theme(target) then
    local mode = vim.g.transparent_enabled and "transparent" or "opaque"
    vim.notify("Theme: " .. target .. " (" .. mode .. ")", vim.log.levels.INFO, { title = "Colorscheme" })
  end
end

local function toggle_transparency()
  vim.g.transparent_enabled = not vim.g.transparent_enabled
  local current = vim.g.colors_name or "tokyonight-night"
  set_theme(current)
  local state = vim.g.transparent_enabled and "ON (transparent)" or "OFF (opaque)"
  vim.notify("Transparency: " .. state, vim.log.levels.INFO, { title = "Colorscheme" })
end

-- Keep editor transparency and opaque floats consistent after any :colorscheme or picker change
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("user_theme_transparency", { clear = true }),
  callback = function()
    apply_transparent_highlights()
  end,
})

return {
  -- 1. Default theme: Tokyo Night (transparent editor/sidebars, opaque floats)
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      style = "night",
      transparent = true,
      styles = {
        sidebars = "transparent",
        floats = "dark",
      },
    },
  },

  -- 2. Craftzdog signature theme: Solarized Osaka
  {
    "craftzdog/solarized-osaka.nvim",
    lazy = false,
    priority = 900,
    opts = {
      transparent = true,
      styles = {
        sidebars = "transparent",
        floats = "dark",
      },
    },
  },

  -- 3. Catppuccin
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    opts = {
      transparent_background = true,
    },
  },

  -- 4. Rose Pine
  {
    "rose-pine/neovim",
    name = "rose-pine",
    lazy = false,
    opts = {
      styles = {
        transparency = true,
      },
    },
  },

  -- 5. Kanagawa
  {
    "rebelot/kanagawa.nvim",
    lazy = false,
    opts = {
      transparent = true,
    },
  },

  -- 6. Gruvbox
  {
    "ellisonleao/gruvbox.nvim",
    lazy = false,
    opts = {
      transparent_mode = true,
    },
  },

  -- Register <leader>t group in which-key
  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>t", group = "themes" },
      },
    },
  },

  -- Set startup theme and theme-switching keymaps in LazyVim
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "tokyonight-night",
    },
    keys = {
      {
        "<leader>th",
        function()
          local ok, builtin = pcall(require, "telescope.builtin")
          if ok then
            builtin.colorscheme({ enable_preview = true })
          else
            vim.cmd("Telescope colorscheme enable_preview=true")
          end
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
