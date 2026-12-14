# AGENTS.md — Dotfiles Engineering Guide

This repository (`~/.config`) manages personal macOS terminal, multiplexer, editor, Git/Docker TUI, and AI CLI configurations. Follow these rules and architectural invariants whenever making changes.

## 1. Golden Rules

1. **English Only**: Write all code comments, Lua/shell notifications, documentation (`README.md`, `AGENTS.md`), and cheatsheets (`cheat/*.md`) in concise, idiomatic English.
2. **Never Commit Secrets or Runtime State**:
   - Strictly excluded via `.gitignore`: `opencode/service.json`, `opencode/antigravity-*`, `opencode/plugins/`, `iterm2/`, `cagent/`, `tmux/plugins/`, `*.log`, `.DS_Store`.
   - Before staging or committing, inspect `git status` and `git diff` to verify no tokens, passwords, sockets, or vendored `.git` directories are included.
3. **Keep Cheatsheets Synchronized**:
   - Whenever you add, remove, or change any user-facing keybinding or command in Neovim, tmux, LazyGit, or OpenCode, update the corresponding file in `cheat/*.md` in the same change.
4. **Declarative Over Imperative**:
   - Declare LazyVim extras in `nvim/lua/config/lazy.lua` (not via `:LazyExtras` TUI state).
   - Declare Mason packages in `nvim/lua/plugins/lsp.lua` `ensure_installed` (not via manual `:Mason` clicks).
   - Declare Treesitter parsers in `nvim/lua/plugins/treesitter.lua`.
5. **Minimal, Focused Changes**:
   - Respect file ownership boundaries below. Do not introduce heavy third-party plugins when a small, native Lua/tmux solution keeps startup instant and zero-dependency.

## 2. File Ownership Map

| Path | Owns |
|---|---|
| `nvim/lua/config/options.lua` | Core Vim options, `vim.g.lazyvim_picker = "telescope"`, indentation, search, window behavior |
| `nvim/lua/config/keymaps.lua` | Craftzdog ergonomics (`te`/`tw`, `ss`/`sv`, `sh/j/k/l`, `<C-a>`, `x`), instant `<leader>w`/`<leader>q`, seamless Neovim↔tmux `Ctrl+h/j/k/l`, cmdline `Ctrl/Opt+j/k` |
| `nvim/lua/config/autocmds.lua` | Small buffer/editor autocmds (`nopaste` on `InsertLeave`, `conceallevel = 0` for JSON/Markdown) |
| `nvim/lua/config/lazy.lua` | `lazy.nvim` bootstrap and declarative `lazyvim.plugins.extras.*` imports (including `inc-rename`) |
| `nvim/lua/plugins/coding.lua` | `blink.cmp` (Insert + Cmdline navigation), `dial.nvim` (`+`/`-`) |
| `nvim/lua/plugins/colorscheme.lua` | Installed themes, favorite theme cycling (`<leader>tn`/`tp`), transparency toggle (`<leader>uT`), opaque float highlight enforcement |
| `nvim/lua/plugins/editor.lua` | Telescope + File Browser (`;f`, `;r`, `;w`, `sf`, `\\`, `;;`, `;e`, `;s`, `;t`), `flash.nvim` (`<leader>j`), `mini.hipatterns` HSL colors, `gitsigns`, `grug-far`, `persistence` (`<leader>S*`), `which-key` (single owner) |
| `nvim/lua/plugins/lsp.lua` | `mason.nvim`, `nvim-lspconfig`, `conform.nvim` (`<C-M-p>` / `<leader>cf`, buffer + visual range), `nvim-lint` (`<C-M-l>` / `<leader>cL`), ESLint Fix All helper |
| `nvim/lua/plugins/treesitter.lua` | `nvim-treesitter` parser list |
| `nvim/lua/plugins/ui.lua` | `incline.nvim`, `bufferline.nvim`, `noice.nvim`, `lualine.nvim` (no clock, `●` unsaved marker), `snacks.nvim` (Dashboard, transparent right-side Explorer with `●` unsaved markers, opaque LazyGit & LazyDocker floats) |
| `tmux/tmux.conf` | tmux prefix (`Ctrl+s`), CSI u extended keys, zero-fork Neovim/fzf passthrough, `Shift+Enter` passthrough, `Ctrl+u`/`Ctrl+d` scroll, top Tokyo Night status bar with HTTP network status, TPM |
| `tmux/scripts/net-status.sh` | Non-blocking real HTTP internet connectivity indicator (`NET` / `OFFLINE`) for tmux `status-right` |
| `lazygit/config.yml` | Authoritative LazyGit config (Tokyo Night theme, Nerd Fonts v3, `nvim-remote`) |
| `opencode/cli.json` | OpenCode TUI theme (`tokyonight`) and keybinds (tracked) |
| `opencode/themes/tokyonight-transparent.json` | Optional custom Tokyo Night theme (available via `/themes`) |
| `opencode/opencode.json` | OpenCode plugin list (tracked) |
| `cheat/*.md` | Terminal Markdown cheatsheets rendered by `cheat` (`glow` + `awk`) |

## 3. Architectural Invariants (Do Not Break)

### Neovim
- **Hybrid LazyVim + craftzdog Style**:
  - Leader is `Space`. Keep LazyVim defaults unless explicitly overridden.
  - Keep `s` unbound in `flash.nvim` (Flash lives on `<leader>j`) so craftzdog `ss`, `sv`, `sh/j/k/l`, `sf` have zero conflict.
  - Keep `+` / `-` owned exclusively by `dial.nvim` in `lua/plugins/coding.lua` — do NOT bind `+` / `-` in `lua/config/keymaps.lua` (which runs on `VeryLazy` and would overwrite `dial.nvim` in Normal mode).
  - Keep `<leader>w` / `<leader>W` (Save) and `<leader>q` / `<leader>Q` (Quit) instant — strip conflicting LazyVim `<leader>w*` / `<leader>q*` proxy groups in `keymaps.lua`, `persistence.nvim` (moved to `<leader>S*`), and `which-key.nvim`.
  - Keep `lualine_z` empty (`opts.sections.lualine_z = {}` in `ui.lua`) — the clock is intentionally omitted in Neovim because the top tmux status bar already displays `%H:%M`.
- **Transparency vs Opaque Floats**:
  - Main editor (`Normal`, `NormalNC`, `SignColumn`, `EndOfBuffer`, `FoldColumn`) and the right sidebar file tree (`Snacks.explorer`) MUST remain **transparent** when `vim.g.transparent_enabled` is `true`. Set its `winhighlight` only via widget-level `wo` in the explorer layout (`ui.lua`) — Snacks rebuilds window opts on every layout update, so runtime `winhighlight` overrides (`on_show`, autocmds) race and get lost.
  - All real floating windows (`NormalFloat`, `FloatBorder`, `SnacksNormal`, `Telescope*`, `BlinkCmp*`, `WhichKey*`, `LazyNormal`, `MasonNormal`, `NoicePopup*`, `lazygit`, `lazydocker`) MUST remain **solid opaque** (`winblend = 0`, solid `bg`).
- **Popup & Search Navigation**:
  - `Ctrl+j/k`, `Opt+j/k` (`<M-j/k>`), and `Ctrl+Opt+j/k` (`<C-M-j/k>`) MUST move down/up consistently across `blink.cmp` (Insert + Cmdline), Telescope (`i` + `n` modes), Snacks picker (`i` + `n`), and native cmdline (`:` / `/`).
  - Keep `{ "<c-k>", false, mode = "i" }` in `nvim-lspconfig` `servers["*"].keys` so LSP Signature Help never hijacks `<C-k>` from `blink.cmp` (Signature Help stays on `gK`).
- **Formatting & Linting Separation**:
  - **`<C-M-p>` / `<leader>cf`** runs the **formatter** (`conform.nvim`, excluding `eslint` LSP, supporting both full-buffer and Visual-range formatting):
    - Web files (`js`, `jsx`, `ts`, `tsx`, `html`, `vue`, `yaml`, `markdown`, `graphql`) use **Prettier**.
    - `css`, `scss`, `less`, `json`, `jsonc`, `go` MUST have `formatters_by_ft[ft] = {}` (via `opts = function(_, opts)` so it overrides LazyVim extras) so both manual format and format-on-save fall back cleanly to **native LSP** (`cssls`, `jsonls`, `gopls`).
  - **`<C-M-l>` / `<leader>cL`** runs the **linter** (`:LspEslintFixAll` / `eslint.applyAllFixes` and/or `nvim-lint`).
- **LazyGit & LazyDocker**:
  - Keep `snacks.nvim` `opts.lazygit.configure = false` so `~/.config/lazygit/config.yml` remains the single source of truth (never overwritten by Snacks' auto-generated theme).
  - LazyDocker lives on `<leader>dd` (symmetric with `<leader>gg` for LazyGit) and reuses the opaque `lazygit` float style.
- **Formatting & Module Style**:
  - Follow `nvim/stylua.toml` (2-space indent, spaces, 120-column width, trailing newline).
  - Keep Lua plugin files ordered consistently: header comment → constants → local helpers → autocmds → `return { ... }` plugin specs.

### tmux
- Prefix is **`Ctrl+s`** (not `Ctrl+b`).
- Status bar MUST remain at the **top** (`set -g status-position top`) and display real HTTP internet connectivity via `#(/bin/sh ~/.config/tmux/scripts/net-status.sh)` alongside current directory and `%H:%M` clock.
- `tmux/scripts/net-status.sh` MUST stay strictly non-blocking (including cold start when no cache exists yet) and verify real HTTP endpoints so dead WAN / captive portals show `OFFLINE` even when Wi-Fi is connected.
- Keep `extended-keys always`, `extended-keys-format csi-u`, and `terminal-features` `extkeys` enabled for Neovim `Ctrl+Opt+*` and OpenCode `Shift+Enter`.
- Keep `C-h/j/k/l` checks using zero-fork tmux format expressions (`if-shell -F "#{m/r:...,#{pane_current_command}}"`) — do not spawn `ps`/`grep` subshells on every keypress.
- Keep `S-Enter` forwarding CSI u (`Escape "[13;2u"`) only when `#{alternate_on}` is active so normal shell prompts still receive plain `Enter`.

### Cheatsheets (`cheat/*.md`)
- Always use clean **2-column Markdown tables** (`| Keys | Action |` or `| Alias | Expansion & Action |`) so `glow` + the `awk` row-divider pipeline in `~/.zshrc` renders cleanly without awkward wrapping at 80–120 columns.

## 4. Verification Checklist

Run these checks after modifying configs and before committing:

```zsh
# 1. Neovim headless startup, conform formatters, dial.nvim Normal '+', and lualine no-clock invariant
nvim --headless "+lua vim.cmd('doautocmd User VeryLazy'); local c=require('conform'); assert(#c.formatters_by_ft.css==0 and #c.formatters_by_ft.json==0 and #c.formatters_by_ft.go==0); assert(vim.tbl_contains(c.formatters_by_ft.typescript, 'prettier')); local plus=vim.fn.maparg('+', 'n', false, true); assert(plus and plus.desc and plus.desc:find('dial')); local ll=require('lualine').get_config(); assert(#(ll.sections.lualine_z or {})==0); print('NVIM OK')" +qa

# 2. tmux script syntax & live reload (when inside tmux)
sh -n ~/.config/tmux/scripts/net-status.sh
tmux source-file ~/.config/tmux/tmux.conf

# 3. Validate JSON files
python3 -m json.tool ~/.config/opencode/cli.json > /dev/null
python3 -m json.tool ~/.config/opencode/opencode.json > /dev/null
python3 -m json.tool ~/.config/opencode/themes/tokyonight-transparent.json > /dev/null
python3 -m json.tool ~/.config/nvim/lazyvim.json > /dev/null

# 4. Check git status for accidental secrets or stray files
git -C ~/.config status
```
