# Zsh Aliases Cheatsheet (Oh My Zsh)

> Source: Oh My Zsh (`~/.zshrc`, `git` plugin enabled).
> Run `alias` to list every active alias, or `alias gaa` to inspect a single one.

## Files & Directories

| Alias | Expansion & Action |
|---|---|
| `ls` | `ls -G` — colorized directory listing |
| `ll` | `ls -lh` — long listing with human-readable sizes |
| `la` | `ls -lAh` — long listing including hidden files (excluding `.` and `..`) |
| `l` / `lsa` | `ls -lah` — long listing including all hidden files |
| `md` | `mkdir -p` — create directory and parent directories |
| `rd` | `rmdir` — remove empty directory |

## Navigation & Shell Utilities

| Alias | Expansion & Action |
|---|---|
| `-` | `cd -` — jump back to previous directory |
| `...` | `../..` — go up 2 levels (`....` = 3, `.....` = 4, `......` = 5) |
| `1`..`9` | `cd -1`..`cd -9` — jump to Nth directory in directory stack |
| `_` | `sudo ` — run following command with `sudo` |
| `history` | `omz_history` — show shell command history |
| `grep` | `grep --color=auto` (excludes `.git`, `.venv`, `.idea`, etc.) |
| `egrep` / `fgrep` | `grep -E` / `grep -F` |

## Git — Status, Staging & Diff

| Alias | Expansion & Action |
|---|---|
| `g` | `git` |
| `gst` | `git status` |
| `gss` | `git status --short` — compact status |
| `gsb` | `git status --short --branch` — compact status with branch header |
| `ga` | `git add` |
| `gaa` | `git add --all` — stage all changes |
| `gapa` | `git add --patch` — stage interactively by hunks |
| `gau` | `git add --update` — stage modified tracked files only |
| `gd` | `git diff` — unstaged working tree diff |
| `gds` / `gdca` | `git diff --staged` / `--cached` — staged changes diff |
| `gdw` | `git diff --word-diff` — inline word diff |
| `gsh` | `git show` — inspect commit details |

## Git — Commits

| Alias | Expansion & Action |
|---|---|
| `gc` | `git commit --verbose` |
| `gcmsg` | `git commit --message` (`gcmsg "feat: ..."`) |
| `gca` | `git commit --verbose --all` — stage tracked files and commit |
| `gcam` | `git commit --all --message` (`git commit -a -m`) |
| `gc!` | `git commit --verbose --amend` — amend last commit |
| `gcn!` | `git commit --verbose --no-edit --amend` — amend last commit keeping message |
| `gcan!` | `git commit --verbose --all --no-edit --amend` |
| `gwip` | Quick WIP commit (`--wip-- [skip ci]`) |
| `gunwip` | Undo last WIP commit (`git reset HEAD~1`) |

## Git — Branches & Switching

| Alias | Expansion & Action |
|---|---|
| `gb` | `git branch` |
| `gba` | `git branch --all` — list local and remote branches |
| `gbd` / `gbD` | `git branch --delete` / `--delete --force` |
| `gbgd` / `gbgD` | Delete local branches whose remote tracking branch is `: gone` |
| `gco` | `git checkout` |
| `gcb` | `git checkout -b` — create and switch to new branch |
| `gcm` | `git checkout $(git_main_branch)` — switch to `main` / `master` |
| `gcd` | `git checkout $(git_develop_branch)` — switch to `develop` |
| `gsw` | `git switch` |
| `gswc` | `git switch --create` — create and switch to new branch |
| `gswm` | `git switch $(git_main_branch)` — switch to `main` / `master` |

## Git — Fetch, Pull & Push

| Alias | Expansion & Action |
|---|---|
| `gf` | `git fetch` |
| `gfa` | `git fetch --all --tags --prune --jobs=10` |
| `gl` | `git pull` |
| `gpr` | `git pull --rebase` |
| `gpra` | `git pull --rebase --autostash` |
| `ggpull` | `git pull origin "$(git_current_branch)"` |
| `gp` | `git push` |
| `gpsup` | `git push --set-upstream origin $(git_current_branch)` — first push of branch |
| `ggpush` | `git push origin "$(git_current_branch)"` |
| `gpf` | `git push --force-with-lease --force-if-includes` — safe force push |
| `gpf!` | `git push --force` — hard force push |
| `gpod` | `git push origin --delete` — delete remote branch |

## Git — Merge, Rebase & Cherry-Pick

| Alias | Expansion & Action |
|---|---|
| `gm` | `git merge` |
| `gma` / `gmc` | `git merge --abort` / `--continue` |
| `gmom` | `git merge origin/$(git_main_branch)` |
| `grb` | `git rebase` |
| `grbi` | `git rebase --interactive` |
| `grbm` | `git rebase $(git_main_branch)` |
| `grba` / `grbc` / `grbs` | `git rebase --abort` / `--continue` / `--skip` |
| `gcp` | `git cherry-pick` |
| `gcpa` / `gcpc` | `git cherry-pick --abort` / `--continue` |

## Git — Stash

| Alias | Expansion & Action |
|---|---|
| `gsta` | `git stash push` — stash modified tracked changes |
| `gstu` | `gsta --include-untracked` — stash including untracked files |
| `gstl` | `git stash list` — list stashes |
| `gstp` | `git stash pop` — apply latest stash and drop it |
| `gstaa` | `git stash apply` — apply latest stash without dropping |
| `gsts` | `git stash show --patch` — show diff of latest stash |
| `gstd` / `gstc` | `git stash drop` / `git stash clear` |

## Git — Logs & History

| Alias | Expansion & Action |
|---|---|
| `glo` | `git log --oneline --decorate` |
| `glog` | `git log --oneline --decorate --graph` |
| `gloga` | `git log --oneline --decorate --graph --all` |
| `glol` | Pretty commit graph with relative dates and authors |
| `glola` | Pretty commit graph across all branches (`--all`) |
| `glg` / `glgp` | `git log --stat` / `git log --stat --patch` |
| `gbl` | `git blame -w` — blame ignoring whitespace changes |
| `grf` | `git reflog` |

## Git — Restore, Reset, Clean & Worktrees

| Alias | Expansion & Action |
|---|---|
| `grs` | `git restore` — discard unstaged changes in file |
| `grst` | `git restore --staged` — unstage file |
| `grh` / `grhs` / `grhh` | `git reset` / `--soft` / `--hard` |
| `groh` | `git reset origin/$(git_current_branch) --hard` — reset branch to origin |
| `grev` | `git revert` — create revert commit |
| `gclean` | `git clean --interactive -d` — interactively delete untracked files |
| `gpristine` | `git reset --hard && git clean --force -dfx` — wipe all local changes |
| `gcl` | `git clone --recurse-submodules` |
| `grt` | `cd` to repository root directory |
| `grv` | `git remote --verbose` |
| `gwt` / `gwta` / `gwtls` / `gwtrm` | `git worktree` (`add` / `list` / `remove`) |
