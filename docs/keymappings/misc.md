# Everything else

## Surround

vim-surround runs with its stock keys; `{char}` is the pair character (`"`, `'`, `)`, `]`, `}`, `t` for an HTML tag, ...).

| Key | Action |
|-----|--------|
| `ys{motion}{char}` | Add a surrounding pair around the motion: `ysiw"` quotes the word under the cursor |
| `cs{old}{new}` | Change one pair into another: `cs'"` turns single quotes into double |
| `ds{char}` | Delete the pair: `ds(` removes the parentheses |
| `S{char}` | In visual mode, wrap the selection |

## Maintenance commands

| Command | Action |
|---------|--------|
| `:ToggleWS` | Toggle whitespace visualization for the current window (defined in `lua/jwa/init.lua`). File buffers start with it on, for the indent guides described below, so the first press turns markers off |
| `:FormatNotOnSave` | Disable format-on-save globally for the session - saves become byte-identical everywhere. In a buffer whose filetype has format-on-save, a yellow warning confirms the change; in one that never formats, the switch flips silently |
| `:FormatOnSave` | Re-enable format-on-save (the default state), same messaging rule |
| `:checkhealth jwa` | The fresh-machine report: everything this config wants that the machine lacks - editor tools, build prerequisites, formatters, linters, language servers |
| `:Lazy` | Open the plugin manager |
| `:Lazy sync` | Install and update plugins |
| `:TSInstall <lang>` | Install a treesitter parser. Rarely needed: every parser nvim-treesitter still maintains is installed at startup when missing (`lua/jwa/plugins/spec/treesitter.lua`) |
| `:TSUpdate` | Update the installed treesitter parsers. It runs in the background, so a headless `+TSUpdate +qa` quits before it finishes; from a shell, wait on it instead: `nvim --headless "+lua require('nvim-treesitter').update():wait(1800000)" +qa` |
| `:checkhealth nvim-treesitter` | List the installed parsers, with what each supports: highlights, locals, folds, indents, injections |

## The working directory stays where you started

The working directory is the directory Neovim was started in - or, when Neovim is started on a directory, that directory: `nvim ..` works in the parent folder, as opening a folder does in other editors. Opening files does not move it: after `nvim .`, opening `a/b/c/d.txt` leaves it where it was, so `:e .`, `:!` and a fresh `:terminal` all start from the launch directory. To move it on purpose, `:cd %:h` goes to the current file's folder. Re-rooting the file tree does not move it either (see [explorer](explorer.md#notes)).

The telescope file and grep pickers do not use it either way: they search the current file's project (see [telescope](telescope.md#where-the-file-and-grep-pickers-search)).

## Indent guides

A faint vertical bar marks every indent step in a file buffer. It is not a plugin: Neovim's own `listchars` paints a repeating pattern across leading spaces, and the pattern is rebuilt per window so its width tracks that buffer's `shiftwidth` - four columns in Lua or Rust, two in Haskell, YAML, OCaml and the rest of the list that gets two-space indents.

Only real files get them. Terminals, the file tree and other scratch buffers stay bare, and `:ToggleWS` still flips markers for whatever window you are in.

The color is settled rather than computed - it does not follow the colorscheme - but there are two of them, `WHITESPACE_FG_DARK` and `WHITESPACE_FG_LIGHT` in `lua/jwa/init.lua`, and `&background` picks between them. Dark gets a dim blue-grey; light gets a grey a clear step **darker** than the background, because on a light scheme a pale bar is the brightest thing on the screen.

One consequence worth knowing if you retune it: Neovim paints every `listchars` marker with a single highlight group, so the indent bars and the trailing-space dots share one color. Trailing whitespace is stripped on save anyway, so it rarely lives long enough for the compromise to bite.

## The phantom final-newline line

File buffers show one extra `~` line below their last line, with no line number and colored like a comment: that is the file's final newline made visible - the `\n` POSIX requires at the end of every text file, which Vim normally keeps implicit.

The line is real and reachable: `j` onto it, and `G` deliberately lands on it - it is the end of the file. On disk nothing changes: the write skips the phantom through end-of-line bookkeeping (no buffer edit involved, so undo history survives saves), files keep exactly one final newline, and deleting the line in the buffer just grows it back.

Keys behave specially on it (Helix semantics):

| Key on the `~` line | Action |
|---------------------|--------|
| `a` or `i` | Insert at the end of the last content line |
| `o` or `O` | Open a new content line at the end of the file |
| `dd`, `x` | Effectively nothing - the final newline is mandatory, so the line restores itself |
| `p` | Pasted text becomes real content at the end of the file; a fresh `~` line grows below |

Terminals, pickers, diff views, and the file tree do not have the line.

> [!NOTE]
> Git does not see it either: gitsigns reads the buffer through a small shim that drops the phantom, so a clean file shows no `+1`, and staging a hunk or the whole buffer never writes the phantom into the index. `:checkhealth jwa` reports the shim's state; if a gitsigns update ever breaks it, phantom lines disable themselves rather than risk the index.

## Colorscheme

**dracula-soft for every file**, Rocq included. A colorscheme is global in Neovim, so a per-filetype theme could only be a switch that repaints the whole UI on crossing a boundary, splits showing other files included; one scheme avoids that entirely. It is set in `lua/jwa/colors.lua`, with overrides on top, and the overrides have a **light branch** too, for a light scheme picked by hand with `:colorscheme` - the `ColorScheme` autocmd re-dresses any scheme the same way. The light values were measured against Neovim's own **`morning`**: italics are stripped from code highlighting (builtin types, specials, todo markers) - markup emphasis in markdown and HTML keeps its slant - and the editor background is repainted - kitty's own deep violet (`#241f38`) on a dark scheme, so the pane blends into the terminal around it, and a dimmed `#bebebe` on a light one, since `morning`'s own grey90 reads as glare beside the dark schemes. The **selection** is repainted with it: `morning` gives Visual a grey within a few steps of its own background, which dimming turned into no contrast at all, so a light scheme gets a blue selection instead of a grey one. The comment, inlay-hint, code-block and float-border colours are tuned against a dark backdrop and would invert their own purpose on a light one, so they are skipped while `&background` is `light`, and the light scheme's own colours show. Both background values are named at the top of `lua/jwa/colors.lua` and are the knobs to turn.

The **cursor and the statusline say the mode in one hue**: green in normal, pink in insert, purple in visual. The cursor takes the **branch text's** shade rather than the block's - a block colour is chosen to carry dark text on top of it, which is the wrong weight for a small rectangle inside the page - and the block's background becomes the cursor's foreground, so the character under it stays legible. **Normal runs the other way**: the scheme's `Cursor` green is kept and the statusline is repainted to match it, rather than the cursor taking lualine's gold. The **branch section** beside the block follows too: lualine writes it in a darker shade of the mode's own hue, so repainting the normal block alone left a green block next to gold text; the same shade is derived from the green instead (`statusline_branch_shade`). A scheme that leaves `Cursor` undefined, as dracula-soft does, keeps lualine's colour on every side. Each mode is named in `'guicursor'` on purpose - a mode left out of it is not drawn by Neovim at all but by the terminal, in the terminal's own colour, which is how insert mode ended up as kitty's pale `#cccccc` block on a light background. Blinking stays off everywhere.

The **statusline** is muted on a light scheme too. lualine's `theme = "auto"` derives its palette from the colorscheme, and from `morning` it derives a pure yellow behind the mode and a pure yellow on the branch - the loudest thing on the screen for the part read last. Every `lualine_*` group has its background mixed towards the editor background and its foreground darkened, so each mode keeps the hue lualine picked while losing the glare; `statusline_mix` and `statusline_shade` in the palette are the knobs. It runs scheduled rather than inline, because lualine rebuilds those groups on `ColorScheme` itself and would otherwise overwrite it. (The old per-filetype switching - 256_noir for web files, dracula on a dark-green background for the rest - was retired 2026-08-23; the alternate schemes in `colors/` and the colorscheme plugins remain installed for `:colorscheme` experiments. The value is a hand copy of the `background` in `~/.config/kitty/modules/general.conf`, so changing one means changing the other.)
