-- File explorer (neo-tree.nvim): a tree in a left sidebar.
--
-- Folders expand in place, so a whole project can be read at a glance,
-- and git status and LSP diagnostics are marked on every entry. Files
-- are created, renamed and deleted with keys (a, r, d, ... - press ? in
-- the tree for the live list) rather than by editing text.
--
-- The global <C-t> (lua/jwa/keymappings/navigation.lua) opens the tree
-- through lua/jwa/explorer.lua, which picks its root and keeps the other
-- windows' sizes; everything about the tree itself is configured here.
--
-- lazy = false: neo-tree takes over from netrw as the directory handler
-- (`nvim some/dir/` opens the tree), so it must be on the runtimepath
-- from startup - lazy-loading would hand directory buffers to netrw.
return {
	"nvim-neo-tree/neo-tree.nvim",
	branch = "v3.x",
	lazy = false,
	dependencies = {
		"nvim-lua/plenary.nvim",
		"MunifTanjim/nui.nvim",
		"nvim-tree/nvim-web-devicons",
	},
	config = function()
		require("neo-tree").setup({
			window = {
				position = "left",
				width = 40,
				mappings = {
					-- Space is <leader> in this config, and the stock
					-- toggle_node on it would make every leader map in the
					-- tree wait out 'timeoutlen'. <CR> already opens a file
					-- and expands or collapses a folder.
					["<space>"] = "none",
				},
			},
			filesystem = {
				-- Off: by default the tree's root and Neovim's cwd move
				-- together, so going up a level (<BS>) or re-rooting (.)
				-- would also change the cwd, which stays where nvim was
				-- started (see docs/keymappings/misc.md).
				bind_to_cwd = false,
				filtered_items = {
					-- Show everything: dotfiles and git-ignored files are
					-- often exactly what is being looked for. H hides them
					-- for the moment.
					hide_dotfiles = false,
					hide_gitignored = false,
					hide_ignored = false,
				},
				-- `nvim some/dir/` opens the tree in the sidebar, the same
				-- place <C-t> puts it, rather than full-window.
				hijack_netrw_behavior = "open_default",
			},
			event_handlers = {
				{
					event = "neo_tree_window_before_open",
					handler = function()
						require("jwa.explorer").remember_sizes()
					end,
				},
				{
					event = "neo_tree_window_after_close",
					handler = function()
						require("jwa.explorer").restore_sizes()
					end,
				},
				{
					-- A file opened from the tree takes a buffer of its own
					-- instead of reusing the empty [No Name] that `nvim .`
					-- or a bare `nvim` starts with, which then sat in the
					-- buffer bar for good.
					event = "file_opened",
					handler = function()
						require("jwa.buffers").drop_empty()
					end,
				},
			},
		})
	end,
}
