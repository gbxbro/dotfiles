# OpenCode Cheatsheet

> Config: `~/.config/opencode/cli.json` (Tokyo Night theme) & `~/.config/opencode/opencode.json` (plugins).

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
| `Ctrl+c` or `<leader>q` | Exit OpenCode |
