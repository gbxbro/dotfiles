# OpenCode Cheatsheet (Leader: `Ctrl+x`)

> Config: `~/.config/opencode/cli.json` (`tokyonight` theme) and `~/.config/opencode/opencode.json`.

## Theme & Appearance

| Keys | Action |
|---|---|
| `Ctrl+x` → `u` → `T` (`<leader>uT`) | Toggle theme dark / light mode |
| `Ctrl+x` → `t` (`<leader>t`) | Open theme picker (`/themes`) |
| `Ctrl+x` → `b` (`<leader>b`) | Toggle session sidebar |

## Prompt Input

| Keys | Action |
|---|---|
| `Enter` | Submit prompt |
| `Shift+Enter` | Insert newline (forwarded via tmux CSI u `\e[13;2u`) |
| `Ctrl+Enter` / `Alt+Enter` | Alternative newline shortcuts |
| `Delete` / `Shift+Delete` | Delete character forward |

## Dialogs & Autocomplete

| Keys | Action |
|---|---|
| `Ctrl+j` / `Ctrl+n` / `↓` | Next item (settings, palette, model list, `/` and `@` completion) |
| `Ctrl+k` / `Ctrl+p` / `↑` | Previous item |

## Models

| Keys | Action |
|---|---|
| `Ctrl+t` | Cycle model variant (reasoning effort) |
| `Ctrl+x` → `v` (`<leader>v`) | Pick model variant (effort) from a list |
| `Ctrl+x` → `m` (`<leader>m`) | List models |
| `F2` / `Shift+F2` | Next / previous recently used model |

## Session & Navigation

| Keys | Action |
|---|---|
| `Ctrl+u` | Scroll session half-page up |
| `Ctrl+d` | Scroll session half-page down |
| `Ctrl+x` → `u` → `u` (`<leader>uu`) | Undo last message (moved from `<leader>u` to free `<leader>uT`) |
| `Ctrl+x` → `r` (`<leader>r`) | Redo message |
| `Ctrl+p` | Open command palette |
| `Ctrl+c` or `Ctrl+x` → `q` | Exit OpenCode |
