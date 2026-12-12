# Dotfiles (`~/.config`)

Personal macOS terminal & editor configuration centered around **Tokyo Night**, **tmux**, **Neovim (LazyVim + craftzdog hybrid)**, **LazyGit**, **LazyDocker**, **OpenCode**, and a local Markdown **`cheat`** CLI.

## Overview

| Component | Stack / Style | Highlights |
|---|---|---|
| **Neovim** | LazyVim v15 + craftzdog hybrid | Transparent editor & sidebar explorer, solid opaque floating windows, Telescope + Flash + `blink.cmp`, clockless `lualine` (time shown in tmux), declarative Mason & LazyExtras |
| **Formatting & Linting** | `conform.nvim` + `nvim-lint` + ESLint LSP | Prettier by default for Web (`Ctrl+Opt+P` / `Space cf`, full buffer or visual range), native LSP for CSS/JSON/Go (`cssls`, `jsonls`, `gopls`), ESLint Fix All & linters (`Ctrl+Opt+L` / `Space cL`) |
| **tmux** | Top native Tokyo Night bar, `Ctrl+s` prefix | Non-blocking real HTTP network status (`NET` / `OFFLINE`), zero-fork Neovim/fzf-aware `Ctrl+h/j/k/l`, CSI u extended keys, `Shift+Enter` passthrough for TUIs, universal `Ctrl+u`/`Ctrl+d` scrolling |
| **LazyGit** | Standalone `~/.config/lazygit/config.yml` | Tokyo Night palette, Nerd Fonts v3, `nvim-remote` file editing, opaque rounded float in Neovim (`Space gg`) |
| **LazyDocker** | Integrated via `snacks.nvim` | Opaque rounded float in Neovim (`Space dd`) matching LazyGit UX |
| **OpenCode** | `cli.json` (`tokyonight` theme) | `Shift+Enter` multiline input, `Ctrl+u`/`Ctrl+d` scrolling, `<leader>uT` (`Ctrl+x u T`) theme mode toggle |
| **Cheatsheets** | `~/.config/cheat/*.md` + `glow` | Comprehensive English terminal cheatsheets (`cheat nvim`, `cheat tmux`, `cheat aliases`, `cheat lazygit`, `cheat opencode`) |

## Repository Structure

```text
~/.config/
├── AGENTS.md                   # Guidelines and invariants for AI coding agents
├── README.md                   # Documentation and bootstrap guide
├── .gitignore                  # Excludes secrets, sockets, logs, and vendored plugins
├── cheat/                      # Terminal Markdown cheatsheets (rendered via `glow`)
│   ├── aliases.md
│   ├── lazygit.md
│   ├── nvim.md
│   ├── opencode.md
│   └── tmux.md
├── lazygit/
│   └── config.yml              # Standalone LazyGit config (authoritative in terminal & Neovim)
├── nvim/
│   ├── init.lua
│   ├── lazy-lock.json
│   ├── lazyvim.json
│   ├── stylua.toml
│   └── lua/
│       ├── config/
│       │   ├── autocmds.lua    # InsertLeave nopaste, conceallevel=0 for JSON/Markdown
│       │   ├── keymaps.lua     # Craftzdog shortcuts, instant Save/Quit, seamless tmux nav
│       │   ├── lazy.lua        # Lazy.nvim bootstrap & declarative LazyVim Extras
│       │   └── options.lua     # Core editor options & Telescope primary picker
│       └── plugins/
│           ├── coding.lua      # blink.cmp (Insert + Cmdline), dial.nvim
│           ├── colorscheme.lua # Transparent editor/sidebars + solid opaque floats + theme cycling
│           ├── editor.lua      # Telescope + File Browser, Flash, HSL colors, gitsigns, which-key
│           ├── lsp.lua         # Declarative Mason, LSP servers, conform.nvim, nvim-lint, hotkeys
│           ├── treesitter.lua  # Treesitter parser bundle
│           └── ui.lua          # Incline, Bufferline, Noice, clockless Lualine, Snacks (Explorer/LazyGit/LazyDocker)
├── opencode/
│   ├── cli.json                # OpenCode TUI theme & keybinds
│   ├── opencode.json           # OpenCode plugins
│   └── themes/
│       └── tokyonight-transparent.json # Optional custom Tokyo Night theme
└── tmux/
    ├── tmux.conf               # Main tmux config (top bar, symlinked at ~/.tmux.conf)
    └── scripts/
        └── net-status.sh       # Non-blocking real HTTP connectivity indicator
```

## Prerequisites (macOS + Homebrew)

Install the core CLI tools and Nerd Font:

```zsh
brew install neovim tmux ripgrep fd fzf git lazygit lazydocker glow
brew install zsh-autosuggestions zsh-syntax-highlighting
brew install --cask font-monofur-nerd-font
```

> Language runtimes (`node` / `pnpm`, `go`) should be available in `PATH` for project-local ESLint/Prettier and `gopls`.

## Installation & Bootstrap

### 1. Clone into `~/.config`

If `~/.config` already exists, initialize in place or back it up first:

```zsh
git clone git@github.com:gbxbro/dotfiles.git ~/.config
```

Or attach to an existing `~/.config` directory:

```zsh
cd ~/.config
git init -b main
git remote add origin git@github.com:gbxbro/dotfiles.git
git fetch origin
git checkout -f main
```

### 2. Create Required Symlinks

```zsh
# tmux reads ~/.tmux.conf by default
ln -sf ~/.config/tmux/tmux.conf ~/.tmux.conf

# macOS LazyGit reads ~/Library/Application Support/lazygit/config.yml by default
mkdir -p "$HOME/Library/Application Support/lazygit"
ln -sf ~/.config/lazygit/config.yml "$HOME/Library/Application Support/lazygit/config.yml"
```

### 3. Install tmux Plugin Manager (TPM)

```zsh
git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm
```

Start `tmux` and press **`Ctrl+s` → `I`** to install `tmux-yank`.

### 4. Configure `~/.zshrc`

Add the environment variables and `cheat` function to `~/.zshrc`:

```zsh
export EDITOR="nvim"
export LG_CONFIG_FILE="$HOME/.config/lazygit/config.yml"

# Terminal cheatsheets (~/.config/cheat/*.md)
cheat() {
  local dir="$HOME/.config/cheat"
  if [[ -z "$1" ]]; then
    echo "Available cheatsheets:"
    for f in "$dir"/*.md(N); do
      echo "  ${f:t:r}"
    done
    return
  fi
  if [[ "$1" == "edit" && -n "$2" ]]; then
    "${EDITOR:-nvim}" "$dir/$2.md"
    return
  fi
  local file="$dir/$1.md"
  if [[ -f "$file" ]]; then
    glow -s dark -w "${COLUMNS:-120}" "$file" | awk '
      {
        clean = $0
        gsub(/\033\[[0-9;]*[a-zA-Z]/, "", clean)
        if (index(clean, "┼") > 0 && index(clean, "─") > 0) {
          sep = $0
          sep_clean = clean
          gsub(/^[ \t]+/, "", sep_clean)
          col_idx = (index(sep_clean, "─") == 1) ? 1 : 2
          in_body = 0
          print
          next
        }
        if (sep != "" && index(clean, "│") > 0) {
          split(clean, cols, "│")
          col1 = cols[col_idx]
          gsub(/[ \t]/, "", col1)
          if (col1 != "") {
            if (in_body) print sep
            in_body = 1
          }
          print
          next
        }
        sep = ""
        in_body = 0
        print
      }
    '
  else
    echo "Cheatsheet '$1' not found. Create it with: cheat edit $1"
  fi
}
```

### 5. iTerm2 Keyboard Settings (Required on macOS)

To ensure `Opt+j/k`, `Alt+j/k`, `Ctrl+Opt+L`, `Ctrl+Opt+P`, and `Shift+Enter` reach tmux, Neovim, and OpenCode cleanly:

1. Open **iTerm2 → Settings (`Cmd+,`) → Profiles → `<your profile>` → Keys → General**:
   - Set **Left Option Key** → **`Esc+`** (Right Option can stay `Normal` if you need macOS special symbols).
2. Under **Keys → Key Bindings**, click **`+`** to add `Shift+Enter` support for OpenCode:
   - **Keyboard Shortcut**: `Shift+Return`
   - **Action**: `Send Escape Sequence`
   - **Esc+**: `[13;2u`

### 6. First Launch of Neovim

Run `nvim` — `lazy.nvim` will install all plugins from `lazy-lock.json`, Treesitter will build parsers, and `mason.nvim` will automatically install all declared LSP servers, formatters, and linters.

## Key Highlights & Quick Reference

### Formatting & Linting in Neovim
- **`Ctrl+Opt+P` / `Space cf`** — Format buffer or visual selection (shows which tool ran):
  - **Prettier** by default for JS, JSX, TS, TSX, HTML, Vue, YAML, Markdown, GraphQL.
  - **Native LSP** for CSS/SCSS/Less (`cssls`), JSON/JSONC (`jsonls`), and Go (`gopls` with `gofumpt`), plus any filetype without a CLI formatter.
- **`Ctrl+Opt+L` / `Space cL`** — Run linter:
  - **ESLint Fix All** (`:LspEslintFixAll`) on JS/TS/React/Vue projects.
  - **`nvim-lint`** (`golangci-lint`, `shellcheck`, etc.) for supported filetypes.
- **`:lsp restart`** — Restart LSP servers on Neovim 0.11+ (or `:e` to reload buffer diagnostics).

### Transparency Design
- **Transparent** (blends with iTerm2 background): Editor buffers, sign/fold columns, and `Snacks.explorer` sidebar tree (toggle with `Space uT`).
- **Opaque** (`#16161e` / theme float bg): All floating overlays — `lazygit`, `lazydocker`, Telescope, `blink.cmp`, hover/diagnostics floats, `which-key`, Mason, and Lazy.

### Built-in Cheatsheets

```zsh
cheat           # list available cheatsheets
cheat nvim      # Neovim keymaps
cheat tmux      # tmux keymaps
cheat aliases   # Oh My Zsh & Git aliases
cheat lazygit   # LazyGit keymaps
cheat opencode  # OpenCode keymaps
cheat edit nvim # edit a cheatsheet in $EDITOR
```
