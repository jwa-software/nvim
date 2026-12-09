# File explorer

*The tree is neo-tree.nvim, configured in `lua/jwa/plugins/spec/neo_tree.lua`; what `Ctrl-T` opens and the window sizes it leaves behind are in `lua/jwa/explorer.lua`.*

`Ctrl-T` (see [navigation](navigation.md)) opens a **file tree** in a 40-column sidebar on the left, and closes it again from anywhere, the tree included. The tree is rooted at the current file's **project** - the nearest `.git` above it, or the file's own folder outside any repository - with the cursor already on the file. From a terminal or an empty buffer it shows the working directory instead.

`Enter` on a folder **expands it in place**, and again collapses it, so a whole project can be read at once. `Enter` on a file opens it in the window you came from and moves the cursor there; the tree **stays open**, so the next file is `Ctrl-W h` and another `Enter`. Starting Neovim on a directory, `nvim some/dir/`, opens the same tree in the same place.

Each entry carries its **git status** and the **diagnostics** of the language server, so a broken or modified file is visible without opening it. **Dotfiles and git-ignored files are shown**; `H` hides them for the moment.

Closing the tree gives the other windows back **the sizes they had before it opened**. Without that, Neovim's `'equalalways'` - on by default - evens out every window whenever one closes, so a split resized by hand snapped back to equal halves. The one case it cannot undo is a split made while the tree is open: the old sizes no longer fit the new set of windows, and the equal share applies as before.

## Keys inside the tree

These are neo-tree's own keys; `?` in the tree shows the live list. The only change made here is `Space`, which neo-tree uses to expand a folder and which is `<leader>` in this config - it is left to the leader, and `Enter` does the expanding.

| Key | Action |
|-----|--------|
| `Enter` | Open a file, or expand / collapse a folder |
| `C` | Collapse the folder under the cursor |
| `z` | Collapse every folder |
| `Backspace` | Re-root the tree one folder up |
| `.` | Re-root the tree at the folder under the cursor |
| `s` / `S` | Open the file in a vertical / horizontal split |
| `t` | Open the file in a new tab page |
| `P` | Preview the file in a float; `l` moves into the preview |
| `/` | Fuzzy-find a file below the root; `f` filters the tree instead, `Ctrl-X` clears the filter |
| `Ctrl-S` | Jump to an entry by typing the label shown beside it |
| `[g` / `]g` | Previous / next file with git changes |
| `H` | Hide or show dotfiles and git-ignored files |
| `R` | Refresh from disk |
| `i` | Show the file's details, such as its size and last-modified date |
| `o` | Sort by: then `n` name, `t` type, `s` size, `m` modified, `c` created, `g` git status, `d` diagnostics |
| `q` or `Ctrl-T` | Close the tree |
| `?` | Neo-tree's own key help |

## Changing files

Files are changed with keys rather than by editing text. Each one asks for a name or a confirmation in a small prompt first.

| Key | Action |
|-----|--------|
| `a` | Create a file in the folder under the cursor. End the name with `/` for a folder. Braces expand as in bash: `file.txt{,.bak}` creates both names |
| `A` | Create a folder |
| `r` | Rename; `b` renames only the part before the extension |
| `d` | Delete - **permanently**, after a yes/no prompt |
| `T` | Move to the desktop's trash instead; `u` undoes it, `U` restores from the trash |
| `c` / `m` | Copy / move, asking for the destination path |
| `y` / `x` then `p` | Copy / cut into neo-tree's clipboard, then paste into the folder under the cursor; `Ctrl-R` empties the clipboard |
| `Tab` | Mark several entries, then act on all of them at once with `d`, `T`, `y` or `x` |

## Git

In the file tree every changed file carries its git state as a small symbol at the right edge - added, modified, deleted, renamed, untracked, ignored, staged, unstaged or in conflict - and its name takes the matching colour. `[g` and `]g` jump between changed files.

Staging and committing happen in a second view of the same sidebar, **git status**, which lists only the files with changes. `<` switches to it from the file tree; after that `<` and `>` cycle through the three views - file tree, open buffers, git status - and `:Neotree git_status` opens it directly. `Enter` there opens the file as usual.

| Key (git status view) | Action |
|-----|--------|
| `ga` | Stage the file under the cursor (`git add`) |
| `gu` | Unstage it, keeping the changes in the file (`git reset -- <file>`) |
| `gt` | Toggle the file between staged and unstaged |
| `A` | Stage everything, new and deleted files included (`git add -A`) |
| `gc` | Commit what is staged, asking for a one-line message (`git commit -m`). `Esc` in the prompt cancels |
| `gg` | Commit, then push straight away |
| `gp` | Push, after a yes/no prompt |
| `gl` | Pull, after a yes/no prompt |
| `gU` | Undo the last commit, leaving its changes staged (`git reset --soft HEAD~1`), after a prompt |
| `gr` | **Discard every change to the file**, staged or not (`git checkout HEAD -- <file>`), after a prompt. There is no undo: unstaged changes thrown away this way are not kept anywhere |

- **`gg` in the git status view is not "go to the top".** It is commit-and-push. It asks for the commit message first, so `Esc` gets out of it; `1G` goes to the top there instead.
- These keys exist only in the git status view. In the file tree, `ga` and the rest are not mapped.
- The view works on whole files. To stage some lines of a file and not others, use gitsigns in the file itself (`<leader>hs`, see [git](git.md)); for branches, rebases, conflicts or a commit message longer than one line, lazygit on `<leader>gg`.
- Push and pull run plain `git push` and `git pull` in the repository, so they use the same remote, branch tracking and credentials as the shell.

## Notes

- **No stray `[No Name]`.** Starting on a directory, or with no file at all, begins with an empty unnamed buffer, and a file opened from the tree takes a buffer of its own rather than reusing it. So the first file opened from the tree removes it - and any other buffer that is unnamed, empty, unchanged and in no window; one with any text in it is never touched.
- **The working directory never moves.** Re-rooting the tree with `Backspace` or `.` changes only the tree; neo-tree's default would move Neovim's working directory along with it, and that binding is switched off (see [misc](misc.md#the-working-directory-stays-where-you-started)).
- Inside the tree, `Ctrl-S` is neo-tree's label jump and `Ctrl-X` clears a filter, not save and cut - there is nothing in a tree to save, and both global keys still work in every other window.
