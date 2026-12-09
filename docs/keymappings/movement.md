# Movement keys

*Defined in `lua/jwa/keymappings/movement.lua`.*

| Key | Mode | Action |
|-----|------|--------|
| `Ctrl-Up` | n, i, v | Scroll up without moving the cursor; in visual mode extend the selection up a line |
| `Ctrl-Down` | n, i, v | Scroll down without moving the cursor; in visual mode extend the selection down a line |
| `Ctrl-Left` | n, i, v | Move one word left; in visual mode extend the selection |
| `Ctrl-Right` | n, i, v | Move one word right; in visual mode extend the selection |
| `Alt-Up` | n, i, v | Move the current line or selected block up, re-indenting |
| `Alt-Down` | n, i, v | Move the current line or selected block down, re-indenting |
| `Alt-H` | n | Make the current window narrower |
| `Alt-L` | n | Make the current window wider |
| `Alt-J` | n | Make the current window shorter |
| `Alt-K` | n | Make the current window taller |
| `Ctrl-W Ctrl-Left` | n | Move the divider one column left, as tmux's `C-Left` does; repeats while `Ctrl` is held (see below) |
| `Ctrl-W Ctrl-Right` | n | Move the divider one column right |
| `Ctrl-W Ctrl-Up` | n | Move the divider one line up |
| `Ctrl-W Ctrl-Down` | n | Move the divider one line down |
| `Ctrl-W %` | n | Split the window side by side, as tmux's `%` does (`Ctrl-W v`) |
| `Ctrl-W "` | n | Split the window top and bottom, as tmux's `"` does (`Ctrl-W s`) |

## Notes

- The resize keys step by 2 and repeat while held. Built-ins cover the one-shot cases: `Ctrl-W =` equalizes, `Ctrl-W _` / `Ctrl-W |` maximize, and `:resize N` sets an exact size. Dragging a window separator with the mouse also works.
- `Ctrl-W` with a **Ctrl-arrow** works the way tmux's `C-b C-arrow` does: the **divider** travels in the arrow's direction, so whether the current window grows or shrinks depends on which side of it you stand - `Ctrl-Left` shrinks a window with a neighbour to its right and grows the rightmost one. `Alt-H/J/K/L` differ on purpose: they always mean narrower, shorter, taller, wider. The prefix is typed **once**: keep `Ctrl` held and every further arrow moves the divider another step, including the arrow's own autorepeat. The run ends when `'timeoutlen'` (a second here) passes with no key, or when any other key arrives - that key is not lost, it runs as usual. For that second, bare `Ctrl-Left/Right` and `Ctrl-Up/Down` move the divider instead of moving by word or scrolling. A count sets the first step: `10 Ctrl-W Ctrl-Left`. With no divider on that axis nothing happens and the Ctrl-arrows stay free.
- `Ctrl-W %` and `Ctrl-W "` are aliases kept for **tmux** muscle memory; the built-in `Ctrl-W v` and `Ctrl-W s` do the same. Mind the naming, which is inverted between the two: tmux calls side-by-side panes a *horizontal* split (`split-window -h`), Vim calls the same layout a *vertical* split (`:vsplit`), after the divider line - and the other way round for top and bottom. Unlike a tmux pane, which starts a fresh shell, the new window shows **the same buffer** - edits appear in both halves - and it opens to the **left** or **above**, with the cursor in it, because `'splitright'` and `'splitbelow'` are off. A count sets its size: `40 Ctrl-W %` is 40 columns wide, `10 Ctrl-W "` 10 lines tall. Normal mode only; in a terminal buffer's terminal mode `Ctrl-W` still goes to the shell.
