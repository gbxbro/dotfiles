# Neovim Cheatsheet (Leader: `Space`)

> Config: `~/.config/nvim` (LazyVim + craftzdog hybrid).
> Quick Save / Quit: `Space w` (all: `Space W`), `Space q` (quit all: `Space Q`).

## Save & Quit

| Keys | Action |
|---|---|
| `Space w` | Save current file |
| `Space W` | Save all open files |
| `Space q` | Close current window / quit Neovim (if last window) |
| `Space Q` | Quit Neovim completely (`:qa`) |

## Search, Files & Navigation (Telescope + Flash + Explorer)

| Keys | Action |
|---|---|
| `;f` | Find project files (respects `.gitignore`, includes hidden files) |
| `;r` | Live grep across project (`ripgrep`, includes hidden files) |
| `;w` | Grep word under cursor across project |
| `sf` | File browser rooted at current buffer directory (`telescope-file-browser`) |
| `\\` | List open buffers |
| `;;` | Resume last Telescope picker |
| `;e` | Workspace diagnostics (errors and warnings) |
| `;s` | Treesitter symbols in current file (functions, types, classes) |
| `;t` | Search Neovim help documentation (`:help`) |
| `Space e` / `Space E` | Toggle right sidebar file explorer (`Snacks.explorer`, root / cwd) |
| `Space Space` | Find files (LazyVim root picker) |
| `Space /` | Live grep (LazyVim root picker) |
| `Space fr` | Recent files |
| `Space sr` | Project-wide search and replace (`grug-far`) |
| `Space j` | Flash Jump — jump anywhere on screen |
| `S` | Flash Treesitter — select syntax node |
| `Ctrl+j/k` or `Opt+j/k` | Move down/up in Telescope, Snacks picker, `:` cmdline, and `/` search |

### Inside Telescope File Browser (`sf`, Normal mode)

| Keys | Action |
|---|---|
| `N` | Create file or directory (append `/` for a folder) |
| `h` | Go to parent directory |
| `/` | Enter Insert mode to filter by name |
| `r` | Rename file or directory |
| `d` | Delete file or directory |
| `c` / `m` | Copy / Move |
| `Ctrl+u` / `Ctrl+d` | Jump 10 items up / down |
| `q` | Close Telescope window |

### Inside Sidebar Explorer (`Space e`)

| Keys | Action |
|---|---|
| `Enter` / `l` | Open file or expand directory |
| `h` / `Backspace` | Collapse directory / go up |
| `a` | Create file or directory |
| `r` / `d` | Rename / delete |
| `c` / `m` | Copy / move |
| `H` / `I` | Toggle hidden files / gitignored files |
| `y` / `p` | Copy path / paste |
| `/` | Filter files |
| `Ctrl+h` | Back to code (from code, `Ctrl+l` enters the tree) |
| `●` after a name | File has unsaved changes |
| `●` after a folder | Unsaved file inside is collapsed or hidden (dotfile / gitignored) |

## Windows, Splits, Tabs & Buffers

| Keys | Action |
|---|---|
| `ss` | Horizontal split |
| `sv` | Vertical split |
| `sh` / `sj` / `sk` / `sl` | Move to left / lower / upper / right window |
| `Ctrl+h/j/k/l` | Seamless navigation across Neovim splits and tmux panes |
| `Ctrl+w` → `←/→/↑/↓` | Resize current split |
| `te` | Open new tab |
| `tw` | Close current tab |
| `Tab` / `Shift+Tab` | Next / previous tab |
| `H` / `L` | Previous / next buffer |
| `Space bd` | Delete current buffer |
| `Space bo` | Delete all other buffers |
| `Space bp` | Pin / unpin current buffer |

## Themes & UI

| Keys | Action |
|---|---|
| `Space th` | Theme picker with live preview (Telescope) |
| `Space tn` / `Space tp` | Cycle next / previous favorite theme |
| `Space uC` | Colorscheme picker (LazyVim default) |
| `Space uT` | Toggle transparent editor & explorer background (floats stay opaque) |
| `Space ub` | Toggle dark / light background |
| `Space uw` | Toggle line wrapping (`wrap`) |
| `Space uh` | Toggle LSP inlay hints |
| `Space ud` | Toggle diagnostics visibility |
| `Space uB` | Toggle inline git blame on current line |
| `Space uZ` / `Space uz` | Toggle window zoom / Zen mode |
| `Space n` / `Space un` | Show notification history / dismiss notifications |

## LSP, Diagnostics, Formatting & Linting

| Keys | Action |
|---|---|
| `gd` | Go to definition |
| `gr` | Find all references |
| `gI` | Go to implementation |
| `gy` | Go to type definition |
| `gD` | Go to declaration |
| `K` | Hover documentation |
| `gK` | Signature help |
| `gl` / `Space cd` | Show floating diagnostics for current line |
| `]d` / `[d` | Next / previous diagnostic |
| `]e` / `[e` | Next / previous error |
| `Space ca` | Code actions (quick fixes, auto-imports, refactors) |
| `Space cA` | Source actions (LSP) |
| `Space co` | Organize imports |
| `Space cr` | Live inline symbol rename (`inc-rename`) |
| `Space cR` | Rename current file (updates LSP imports) |
| `Ctrl+Opt+P` / `Space cf` | Format buffer/selection (Prettier default; native LSP for CSS/JSON/Go) |
| `Ctrl+Opt+L` / `Space cL` | Run linter: `ESLint Fix All` (JS/TS) or `nvim-lint` (`golangci-lint`, `shellcheck`) |
| `Space uf` / `Space uF` | Toggle autoformat on save (global / current buffer) |
| `Space cl` | Attached LSP clients & config (`Lsp Info`) |
| `:lsp restart` | Restart all LSP servers for current file (or `:lsp restart eslint`) |
| `:e` | Reload buffer from disk and re-trigger LSP diagnostics |
| `Space xx` | Project diagnostics panel (`trouble.nvim`) |

## Completion (`blink.cmp`, Insert & Cmdline)

| Keys | Action |
|---|---|
| `Ctrl+j/k` or `Opt+j/k` | Select next / previous item (also `Ctrl+n`/`Ctrl+p` and `Ctrl+Opt+j/k`) |
| `Enter` | Accept selected completion item |
| `Ctrl+Space` | Trigger menu / toggle documentation |
| `Ctrl+e` | Cancel / close menu |
| `Ctrl+f` / `Ctrl+b` | Scroll documentation window down / up |
| `Tab` / `Shift+Tab` | Jump forward / backward across snippet placeholders |

## Editing & Text Manipulation

| Keys | Action |
|---|---|
| `Ctrl+a` | Select entire file |
| `x` | Delete character without overwriting clipboard register |
| `+` / `-` | Smart increment / decrement (`dial`: numbers, booleans, dates, `const`/`let`, `&&`/`\|\|`) |
| `g+` / `g-` | Sequential increment / decrement in visual selection (`dial`) |
| `gcc` / `gc` (Visual) | Toggle comment on line or selection |
| `gsa{motion}{char}` | Add surrounding (`mini.surround`, e.g. `gsaiw"` wraps word in quotes) |
| `gsd{char}` | Delete surrounding (e.g. `gsd"`) |
| `gsr{old}{new}` | Replace surrounding (e.g. `gsr"'`) |
| `Alt+j` / `Alt+k` | Move line or visual selection down / up |

## Git & Docker

| Keys | Action |
|---|---|
| `Space gg` / `Space gG` | Open `lazygit` (project root / cwd; config `~/.config/lazygit/config.yml`) |
| `Space dd` | Open `lazydocker` (containers, logs, compose) |
| `]h` / `[h` | Next / previous git hunk |
| `Space ghp` | Preview current hunk diff |
| `Space ghs` / `Space ghr` | Stage / reset current hunk |
| `Space ghb` | Full git blame for current line |
| `Space gl` / `Space gL` | Git log (project root / cwd) |
| `Space gB` / `Space gY` | Open / copy git remote URL in browser |

## System, Terminal & Sessions

| Keys | Action |
|---|---|
| `Space l` | Lazy plugin manager |
| `Space cm` | Mason tool status (tools declared in `lua/plugins/lsp.lua`) |
| `Ctrl+/` or `Space ft` | Toggle floating terminal (project root; `Space fT` for cwd) |
| `Space Ss` / `Space Sl` | Restore session for current project / restore last session |
| `Space SS` / `Space Sd` | Select saved session / disable session saving |
