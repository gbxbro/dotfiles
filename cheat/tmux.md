# tmux Cheatsheet (Prefix: `Ctrl+s`)

> Config: `~/.config/tmux/tmux.conf` (symlinked at `~/.tmux.conf`).
> Top Tokyo Night status bar with real HTTP network indicator (`NET` / `OFFLINE`), CSI u extended keys, seamless Neovim & OpenCode passthrough.

## Prefix & Configuration

| Keys | Action |
|---|---|
| `Ctrl+s` | Prefix key (replaces default `Ctrl+b`) |
| `Ctrl+s` → `r` | Reload `~/.config/tmux/tmux.conf` |
| `Ctrl+s` → `:` | Open tmux command prompt |
| `Ctrl+s` → `?` | List all active keybindings |

## Panes & Splits

| Keys | Action |
|---|---|
| `Ctrl+s` → `\|` | Vertical split (left / right, keeps current directory) |
| `Ctrl+s` → `-` | Horizontal split (top / bottom, keeps current directory) |
| `Ctrl+h/j/k/l` | Switch panes without prefix (passes through seamlessly to Neovim & fzf) |
| `Ctrl+j/k` in OpenCode | Passed to OpenCode for list navigation (use `Ctrl+s` → `j/k` for panes) |
| `Ctrl+s` → `h/j/k/l` | Force switch tmux pane with prefix |
| `Ctrl+s` → `Ctrl+Arrows` | Resize current pane |
| `Ctrl+s` → `z` | Toggle pane fullscreen zoom |
| `Ctrl+s` → `x` | Close current pane |
| `Ctrl+s` → `{` / `}` | Swap pane with previous / next pane |
| `Ctrl+s` → `q` | Flash pane numbers (press digit to jump) |
| `Ctrl+s` → `!` | Break current pane into its own window |

## Windows (Tabs)

| Keys | Action |
|---|---|
| `Ctrl+s` → `c` | Create new window (keeps current directory) |
| `Ctrl+s` → `1..9` | Switch to window by number (1-indexed) |
| `Ctrl+s` → `n` / `p` | Next / previous window |
| `Ctrl+s` → `,` | Rename current window |
| `Ctrl+s` → `&` | Close current window (with confirmation) |
| `Ctrl+s` → `w` | Interactive window & session tree picker |

## Sessions

| Keys | Action |
|---|---|
| `Ctrl+s` → `d` | Detach from session (keeps running in background) |
| `Ctrl+s` → `s` | Switch between sessions interactively |
| `Ctrl+s` → `$` | Rename current session |
| `tmux new -s name` | Create a named session (from shell) |
| `tmux ls` | List running sessions (from shell) |
| `tmux a -t name` | Attach to a session (from shell) |
| `tmux kill-session -t name` | Kill a session (from shell) |

## Scrolling & Vi Copy Mode

| Keys | Action |
|---|---|
| `Ctrl+u` / `Ctrl+d` | Half-page scroll up / down (enters copy mode in shell; passes through to TUIs) |
| `Ctrl+s` → `Ctrl+u` / `Ctrl+d` | Send literal `Ctrl+u` / `Ctrl+d` to shell |
| `Ctrl+s` → `[` | Enter Vi copy mode manually |
| `v` (in copy mode) | Begin visual selection |
| `y` (in copy mode) | Yank selection to macOS clipboard (`tmux-yank`) and exit copy mode |
| `/` / `?` (in copy mode) | Search forward / backward in scrollback buffer |
| `q` / `Esc` | Exit copy mode |

## Plugins (TPM)

| Keys | Action |
|---|---|
| `Ctrl+s` → `I` | Install plugins listed in `tmux.conf` |
| `Ctrl+s` → `U` | Update installed TPM plugins |
| `Ctrl+s` → `Alt+u` | Uninstall plugins removed from `tmux.conf` |
