-- ============================================================================
-- Colorschemes (selected per-filetype by lua/jwa/colors.lua).
--
-- Only `dracula` below is actively set by colors.lua today; the rest are
-- kept installed for experimentation. The other theme colors.lua uses --
-- `256_noir` -- plus the currently-unused `green` and `minimo` live in
-- this config's own colors/ directory and need no plugin at all.
--
-- Note: nvim-lspconfig was previously listed alongside these. It is no
-- longer needed because we use the native vim.lsp.config() /
-- vim.lsp.enable() API in lua/jwa/lsp/, and every server file
-- supplies its own cmd, filetypes, and root_markers via
-- helpers.define_server.
--
-- Removed (2026-08), both dead upstream since 2022 and referenced nowhere:
--   * Yazeed1s/minimal.nvim -- an old comment here claimed it provided the
--     `minimo` theme; it actually provided `minimal` / `minimal-base16`.
--     `minimo` is the local colors/minimo.vim and survives the removal.
--   * cormacrelf/vim-colors-github
-- ============================================================================

return {
	"ellisonleao/gruvbox.nvim",
	"Mofiqul/dracula.nvim", -- active theme for colors.lua group (b)
	"folke/tokyonight.nvim", -- tokyonight family (night / storm / moon / day)
	"vague-theme/vague.nvim", -- moved from vague2k/vague.nvim (repo transferred)
	-- oxocarbon. Its rockspec declares fennel as a dependency, which makes
	-- lazy.nvim add `build = "rockspec"` and try to compile fennel through
	-- luarocks - and that needs a Lua 5.1 this machine does not have (5.4 is
	-- installed), so the build failed. Fennel is only the author's source
	-- language: the repo ships the compiled lua/ tree, which is all the
	-- colorscheme needs. `build = false` here wins over the injected one,
	-- because lazy chains a plugin's spec fragments with later ones shadowing
	-- earlier, and a package's own fragment is added before this file's.
	{ "nyoom-engineering/oxocarbon.nvim", build = false },
	"e-q/okcolors.nvim", -- okcolors / okcolors-sharp / okcolors-smooth
	"Mofiqul/vscode.nvim", -- vscode
	"kungfusheep/mfd.nvim", -- mfd and 17 variants, mfd-amber ... mfd-stealth
	"yorickpeterse/vim-paper", -- paper, a light theme the colour of notebook paper
	-- colibri. Vimscript, and unchanged upstream since 2022 - which for a
	-- colorscheme is a finished thing rather than a dead one, there being no
	-- API underneath it to rot. Ships a dark scheme and an experimental light
	-- one, chosen with 'background'.
	"archseer/colibri.vim", -- colibri
	-- modern-borland, the Turbo Pascal / Turbo C++ palette with a few colours
	-- lifted for readability. `borland` is the same file kept as an alias and
	-- warns on load, so the name to write is `modern-borland`.
	"letorbi/vim-colors-modern-borland",
}
