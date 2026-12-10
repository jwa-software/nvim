-- typewriter: the entry point for `:colorscheme typewriter`.
--
-- Neovim finds a colourscheme by this file's name in a colors/ directory,
-- so it has to live here. It only resets the highlights and hands over; the
-- scheme itself is lua/jwa/typewriter/.
--
-- 'background' is set before `highlight clear`, the order the stock schemes
-- use: the clear restores Neovim's defaults for whichever background is in
-- force, and those are what any group the scheme does not name falls back
-- to.
vim.o.background = "light"
vim.cmd("highlight clear")
vim.g.colors_name = "typewriter"

require("jwa.typewriter").load()
