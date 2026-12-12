# LazyGit Cheatsheet

> Config: `~/.config/lazygit/config.yml` (open inside Neovim via `Space gg` / `Space gG`).

## Panels & Navigation

| Keys | Action |
|---|---|
| `1`..`5` | Jump to Status / Files / Branches / Commits / Stash panel |
| `h` / `l` (or `←` / `→`) | Switch between side panels |
| `j` / `k` | Move down / up in active list |
| `[` / `]` | Switch tabs inside current panel |
| `PgUp` / `PgDn` | Scroll main diff view up / down |
| `/` | Filter / search current panel |
| `+` / `_` | Expand / shrink screen mode (normal / half / full) |
| `?` | Show keybindings menu for current context |
| `q` | Quit LazyGit |

## Staging & Files

| Keys | Action |
|---|---|
| `Space` | Stage / unstage selected file or line |
| `a` | Stage / unstage all files |
| `Enter` | Enter hunk/line staging mode for selected file |
| `v` (in staging view) | Select range of lines to stage |
| `d` | Discard changes (file or hunk) |
| `e` | Open selected file in parent Neovim instance (`nvim-remote`) |
| `o` | Open file in default macOS app |
| `i` | Add selected file to `.gitignore` |

## Commits & Sync

| Keys | Action |
|---|---|
| `c` | Commit staged changes (inline message) |
| `C` | Commit using `$EDITOR` (`nvim`) |
| `A` | Amend last commit with staged changes |
| `w` | Reword last commit message |
| `p` / `P` | Pull / Push |
| `f` | Fetch |
| `z` / `Ctrl+z` | Undo / Redo last git action (via reflog) |

## Branches, Rebase & Stash

| Keys | Action |
|---|---|
| `Space` (Branches) | Checkout selected branch |
| `n` (Branches) | Create new branch |
| `d` (Branches) | Delete branch |
| `M` (Branches) | Merge selected branch into current branch |
| `r` (Branches) | Rebase current branch onto selected branch |
| `s` (Commits) | Squash commit into previous commit |
| `i` (Commits) | Start interactive rebase from selected commit |
| `s` / `S` (Files) | Stash all changes / open stash options menu |
| `Space` / `g` (Stash) | Apply / Pop selected stash |
| `x` | Open menu of all actions for current panel |
