# OpenCode Cheatsheet (Leader: `Ctrl+x`)

> Config: `~/.config/opencode/cli.json`, `~/.config/opencode/themes/tokyonight-transparent.json`, and `~/.config/opencode/opencode.json`.

## Theme & Appearance

| Keys | Action |
|---|---|
| `Ctrl+x` → `u` → `T` (`<leader>uT`) | Toggle background transparency (`dark` = transparent, `light` = opaque Tokyo Night) |
| `Ctrl+x` → `t` (`<leader>t`) | Open theme picker (`/themes`) |
| `Ctrl+x` → `b` (`<leader>b`) | Toggle session sidebar |

## Prompt Input

| Keys | Action |
|---|---|
| `Enter` | Submit prompt |
| `Shift+Enter` | Insert newline (forwarded via tmux CSI u `\e[13;2u`) |
| `Ctrl+Enter` / `Alt+Enter` / `Ctrl+j` | Alternative newline shortcuts (work even over basic SSH) |
| `Delete` / `Shift+Delete` | Delete character forward |

## Session & Navigation

| Keys | Action |
|---|---|
| `Ctrl+u` | Scroll session half-page up |
| `Ctrl+d` | Scroll session half-page down |
| `Ctrl+x` → `u` → `u` (`<leader>uu`) | Undo last message (moved from `<leader>u` to free `<leader>uT`) |
| `Ctrl+x` → `r` (`<leader>r`) | Redo message |
| `Ctrl+p` | Open command palette |
| `Ctrl+c` or `Ctrl+x` → `q` | Exit OpenCode |
