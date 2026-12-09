# Editor keys

*Defined in `lua/jwa/keymappings/editor.lua`.*

Familiar shortcuts from mainstream editors, layered on top of Vim without touching its core motions.

## What `Ctrl-S` does

`Ctrl-S` checks the file on disk before writing, so it never silently overwrites changes someone else made while you were editing:

| Situation | What happens |
|-----------|--------------|
| Only you changed the buffer | Ordinary save - but only when the buffer actually differs from the file. Pressing `Ctrl-S` on something you have not edited does nothing at all, rather than rewriting identical bytes and bumping the file's timestamp under whatever is watching it. `:w` is still there when you want the write to happen regardless |
| Only the disk changed (you have no unsaved edits) | The buffer refreshes to the newest on-disk version; nothing is written, and a notice says so |
| Both changed | A prompt asks which version wins: `Mine` overwrites the disk, `Theirs` discards your edits and loads the disk version, `Cancel` (the default) leaves your edits in the buffer and their version on disk |
| The buffer has no file yet | Nothing is written; a one-line message says to give it a name with `:w <path>` |

A save that fails for any other reason - a read-only file, a folder you cannot write to - reports the editor's own one-line error, as `:w` would, rather than a Lua stack trace.

The same watchfulness applies in the background: when Neovim notices an outside change (for example on window focus), clean buffers quietly follow the disk, and a buffer with unsaved edits is kept and flagged once - the decision then waits for your next `Ctrl-S`.

| Key | Mode | Action |
|-----|------|--------|
| `Ctrl-S` | n, i, v | Disk-aware save (see below). In visual mode the selection is dropped first |
| `Ctrl-Q` | n | Quit the window. In insert mode it shows an error instead, telling you to press Esc first |
| `Ctrl-Q` | v | Leave visual or select mode for normal, as `Esc` and `Ctrl-D` do. It quits nothing - but a second press, now in normal mode, quits the window |
| `:q` | cmdline | Quit the window, as always; unsaved work is refused with **one line** naming the buffer and how to save it (see below) |
| `:w <path>` | cmdline | **Save as**: write the buffer to `<path>` and carry on editing `<path>` (see below). `:w` alone saves as always |
| `Ctrl-C` | v | Copy the selection to the system clipboard |
| `Ctrl-X` | v | Cut the selection to the system clipboard |
| `Ctrl-C` | n | Copy the current line to the system clipboard; a count takes that many lines |
| `Ctrl-X` | n | Cut the current line to the system clipboard; a count takes that many lines |
| `Ctrl-D` | v | Leave visual or select mode for normal, as `Esc` does |
| `Esc` | t | Leave terminal mode for normal mode, without closing the terminal; `i` or `a` goes back in |
| `Ctrl-A` | n, i | Select the whole file |
| `Ctrl-U` | n | Undo |
| `Ctrl-Z` | n | Undo |
| `Ctrl-R` | n | Redo (built in) |
| `Ctrl-R` | v | Search-and-replace the selected text across the file: the command line is pre-filled and previews live |
| `Ctrl-/` | n, v | Toggle comments on the current line or selection |
| `Shift-arrows` | n | Start a selection and extend it in that direction |

## Notes

- In insert mode `Ctrl-R` keeps its built-in meaning: insert from a register.
- `Ctrl-_` triggers the same comment toggle: older terminals and default tmux send the physical Ctrl+/ keypress as `Ctrl-_`.
- **`:w <path>` is Save As.** Vim's own `:w <path>` writes a copy and leaves you on the old file; here the buffer becomes `<path>`, as `:saveas` does, so the next save goes to the new file and the old file on disk keeps the content it had at its last save. An existing `<path>` is refused with E13, as before, and `:w! <path>` overwrites it. Everything else about `:w` is untouched: `:w` alone, `:w !cmd`, `:w >> file`, `++opt` arguments, and a ranged `:'<,'>w part.txt`, which still writes just the selected lines to a copy. It works by rewriting a `w` typed at the start of the command line into the user command `:W` the moment the space after it is typed, so the line visibly changes from `w` to `W`; `:W` on its own simply saves, which also catches a `:w` typed with Shift held.
- **Quitting with unsaved work** - `:q` or `Ctrl-Q` in the last window - prints one line saying which buffer holds the changes and what to do: `This buffer has unsaved changes: save it with Ctrl-S, or quit without saving with :q!`, or `give it a name with :w <path>` for a buffer that has no file yet. Neovim's own refusal is two errors, E37 and E162, behind a hit-enter prompt. `:q` reaches it the same way `:w <path>` does: a `q` typed alone at the start of the command line becomes `:Q` once the line is ended, and `:q!`, `:qa`, `:wq` and the rest are untouched.
- `Ctrl-C`, `Ctrl-X` and the terminal's own `Ctrl-Shift-V` make the familiar copy / cut / paste trio. Copy and cut name the `+` register outright: with `'clipboard'` set to `unnamedplus` a plain `y` already lands there, but these keys promise the **system** clipboard whatever that option says.
- Normal-mode `Ctrl-C` costs nothing that matters: a mapped `Ctrl-C` applies only while Neovim is waiting for a key, and a command that is busy is still interrupted by it (`:h map_CTRL-C`). The exception is a **Rocq buffer**, where Coqtail binds `Ctrl-C` to interrupt Rocq and a buffer-local mapping outranks this one - there `Ctrl-C` still interrupts and does not copy. Normal-mode `Ctrl-X` costs Vim's decrement of the number under the cursor; `Ctrl-A` still increments.
- Visual `Ctrl-C` used to do nothing but cancel the selection; that job is `Ctrl-D` now. It goes through a callback rather than a plain `<Esc>` because, as a mapping's string, `<Esc>` does not leave **Select mode** entered from a snippet placeholder - the same quirk the visual `Ctrl-S` works around. Binding it costs Vim's half-page scroll in visual mode.
- **`Esc` in a terminal** (`:terminal`, the utop REPL) stops at Neovim: the terminal drops to normal mode, where its output scrolls, searches and copies like any buffer, and the program inside keeps running. Vim's own `Ctrl-\ Ctrl-N` does the same and still works. The cost is that the program no longer receives `Esc` - a shell loses its `Esc`-prefixed keys, and a full-screen tool run inside (a nested Neovim, `fzf`, `htop`) cannot be sent one. The **lazygit float** is exempt: lazygit cancels and closes its popups with `Esc`, so there it goes to lazygit, and `Ctrl-\ Ctrl-N` is the way out.
- **Why the terminal cannot copy for you.** `Ctrl-Shift-V` pastes in any program because the terminal reads the clipboard and types the text in. `Ctrl-Shift-C` copies only the **terminal's** selection, and a Neovim selection is not one: it is Neovim repainting cells in another colour, and with `mouse=nvi` a mouse drag goes to Neovim too. Hold **Shift** while dragging to make a terminal selection instead - but that copies the screen as drawn, line numbers, guides and concealed symbols included, where `Ctrl-C` copies the file's own text.
