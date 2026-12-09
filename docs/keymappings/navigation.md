# Navigation keys

*Defined in `lua/jwa/keymappings/navigation.lua`.*

| Key | Mode | Action |
|-----|------|--------|
| `Ctrl-T` | n | Toggle the file tree: a neo-tree sidebar rooted at the current file's project, with the file revealed (see [explorer](explorer.md)) |
| `]b` | n | Next buffer - the tab to the right in the bar |
| `[b` | n | Previous buffer - the tab to the left |
| `Ctrl-Shift-Right` | n | Next buffer, the same walk as `]b` |
| `Ctrl-Shift-Left` | n | Previous buffer, the same walk as `[b` |
| `<leader>bd` | n | Close the current buffer, keeping its window open (see below) |
| `Ctrl-Shift-W` | n | Close the current buffer, the same way |
| `Ctrl-D` | n | Close the current buffer, the same way again, on a key that needs no terminal support |
| `Ctrl-O` | n | Jump back in cursor-position history, often across buffers (built in, `:h CTRL-O`) |
| `Ctrl-I` | n | Jump forward again (built in, `:h CTRL-I`) |
| `Ctrl-^` | n | Flip between the current and previous buffer (built in) |

## The buffer bar

Every open file gets a tab along the top of the window, the way Notepad++ and Visual Studio show them, divided by a plain grey `|`: the file name - no filetype icon, the extension already says what a file is - a dot while there are unsaved changes, and the parent directory added automatically when two open files share a name. Error and warning counts from the language server appear on each tab, so a file breaking while you are looking at another one is visible instead of silent. The bar stays put with a single file open, and clicking a tab switches to it. It comes from bufferline.nvim (`lua/jwa/plugins/spec/bufferline.lua`).

One colour note, because the symptom points away from the cause: a highlight used in the tabline is **combined** with `TabLineFill` rather than replacing it, so a single attribute there reaches every tab. `morning` ships that group as bare `reverse`, which drew the whole bar inverted - blue foregrounds as blue backgrounds - while bufferline's own groups, read one by one, were correct. `lua/jwa/colors.lua` replaces it with a flat background. Under a light scheme set by hand, the same pass also repaints the **inactive tabs** - they take their foreground from the scheme's comment colour, pure blue in `morning`, which put the loudest thing in the bar on the buffers you are not looking at - in a light purple that recedes. The rule matches on the colour rather than on a list of group names, so a bufferline update cannot leave one behind. The same pass strips **italics and bold** from every `BufferLine*` group in both schemes - a tab already says which buffer it is by its name and its colour - and it runs there rather than in the config-wide italic sweep because bufferline rebuilds its groups on `ColorScheme`, after that sweep.

The bar is painted on the **background of the window you are in**, which is usually the editor's. A Rocq window has a page of its own ([the Rocq themes](lsp/rocq.md#the-rocq-themes)); under `rocq-light` that is cream, so there the bar turns the same cream and the focused tab's name is drawn black, and moving to a window on the dark scheme turns it back. The repaint is in `lua/jwa/plugins/spec/bufferline.lua`, and it runs on window changes as well as on buffer ones for that reason, and again when `:RocqTheme` switches.

There is no second list to keep in step: the bar draws Neovim's own listed buffers, so opening a file adds a tab and `<leader>bd` removes one. Left-to-right on screen is the same order `]b` walks forward through.

That last point is only true because the ordering is left at its default. Sorting by directory or extension, or dragging a tab to a new position, would impose an order that `:bnext` cannot follow - it is hardcoded to buffer numbers. `]b` and `[b` are therefore bound to bufferline's own cycle commands rather than `:bnext`, so they keep following the bar if that ever changes.

## Notes

- The keys available *inside* the file tree are documented in [explorer](explorer.md).
- **Closing a buffer keeps its window.** Plain `:bdelete` closes every window showing the buffer, so with the file tree open beside one editing window, closing the file left the tree alone on screen. The close keys - and clicking a tab's close icon, or right-clicking the tab - first give each such window another buffer: the one you were in before, else the previous one in the bar, else an empty buffer when the closed file was the last. A file with **unsaved changes is refused**, as `:bdelete` refuses it; `:bdelete!` discards them. Terminals and other special buffers go through plain `:bdelete` and its usual rules. The logic is in `lua/jwa/buffers.lua`.
- `Ctrl-O` / `Ctrl-I` record every jump - `gd`, a search, `gg`/`G`, a telescope pick - so they return to the places you have actually been, including several stops inside one file.
- `]b` / `[b` treat the buffer list as a ring. With a single buffer open they warn instead of switching.
- `Ctrl-Shift-Left` / `Ctrl-Shift-Right` run the same two functions, and they reach Neovim only if the terminal sends them. **kitty binds this pair to its own tab switching by default** (`~/.config/kitty/modules/tabs.conf`), and `Ctrl-Shift-W` to closing a tab; all three are unbound there so they pass through. In any other terminal the bracket pair and `<leader>bd` work regardless.
- Closing a tab in kitty is what `Ctrl-Shift-W` gave up. A tab still closes when its shell exits, and `Ctrl-Shift-Q` closes the window.
