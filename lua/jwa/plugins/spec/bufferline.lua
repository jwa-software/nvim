-- A tab bar across the top listing every open buffer (bufferline.nvim).
--
-- The goal is the one every mainstream editor already meets: see at a glance
-- which files are open, and know where [b / ]b are about to take you
-- (2026-09-07, user request).
--
-- It does NOT keep a buffer list of its own. What it draws is Neovim's list
-- of listed buffers, so opening a file adds a tab and :bdelete removes one,
-- with nothing to keep in sync. The ORDER is the same story: upstream's
-- default `sort_by = "id"` is the buffer number, which is exactly the order
-- :bnext and :bprevious walk. Left-to-right on screen and forward with ]b are
-- the same direction, by default, without configuring anything.
--
-- That default is deliberately left alone. Setting sort_by to "directory",
-- "extension" or "insert_after_current" - or dragging a tab with
-- :BufferLineMoveNext - imposes an order Neovim's own :bnext cannot follow,
-- because :bnext is hardcoded to buffer numbers. The keymaps in
-- keymappings/navigation.lua call bufferline's cycle commands rather than
-- :bnext for exactly that reason: today the two behave identically, and if a
-- custom order is ever wanted, the keys keep following what the eye sees
-- instead of quietly disagreeing with it.
--
-- Loads eagerly (no event/ft/cmd trigger), like lualine: it is always-visible
-- chrome, and its commands have to exist before the first ]b.
return {
	"akinsho/bufferline.nvim",
	config = function()
		-- Repaint the whole bar on the editor background (2026-09-07, user
		-- request). The scheme gives bufferline four or five slightly
		-- different darks - fill #1c1c1c, inactive tabs #0f1014, the selected
		-- one #292a35 - none of which is Normal's #000000, so the bar reads
		-- as a lighter band pasted above the buffer.
		--
		-- Done as a sweep rather than a list because there are dozens of
		-- BufferLine* groups and nearly all carry a background: naming them
		-- would be a table nobody could keep correct across plugin updates.
		-- Every other attribute is preserved, so the tabs keep whatever
		-- foreground, bold and underline the scheme gave them - only the
		-- background is forced.
		--
		-- Read from the live Normal rather than a literal, so it follows the
		-- editor background instead of needing to be recomputed with it.
		-- Deferred through vim.schedule inside the ColorScheme handler
		-- because lua/jwa/colors.lua repaints Normal from its own
		-- ColorScheme autocmd; reading during the event would race it and
		-- could catch the scheme's background instead of ours.
		-- Perceived brightness of a 0xRRGGBB colour, on the usual luma weights.
		-- Only ever asked one question: is this a light page or a dark one.
		local function is_light(rgb)
			local r = math.floor(rgb / 65536) % 256
			local g = math.floor(rgb / 256) % 256
			local b = rgb % 256
			return 0.299 * r + 0.587 * g + 0.114 * b > 128
		end

		local function match_normal_background()
			-- The background the CURRENT WINDOW is drawn on, which is not
			-- always the global Normal. A window can be given a page of
			-- its own in two ways, and each is asked in turn, so which
			-- window decides is stated here rather than left to how a
			-- lookup of "Normal" happens to resolve:
			--
			--   * the Rocq themes, which draw a Rocq source window from a
			--     highlight namespace of their own;
			--   * a 'winhighlight' remap of Normal to another group.
			--
			-- Without either it is the global group, read as defined - it
			-- is never a link, so there is nothing to follow.
			local function window_normal()
				local rocq = require("jwa.rocq_theme")
				if rocq.draws(vim.api.nvim_get_current_win()) then
					-- Empty rather than nil when the theme has no page
					-- colour to give, so the caller's one check covers it.
					return rocq.colours("Normal") or {}
				end
				local remap = vim.opt_local.winhighlight:get().Normal
				if remap then
					return vim.api.nvim_get_hl(0, { name = remap, link = false })
				end
				return vim.api.nvim_get_hl(0, { name = "Normal" })
			end
			local normal = window_normal()
			if not normal.bg then
				return
			end
			-- Groups with no background of their own are included: in the
			-- tabline those are drawn on TabLineFill's (#292a35 here), which
			-- showed as a grey cell around the focused tab's indicator.
			-- Links are left alone; they take the target's background.
			for name, def in pairs(vim.api.nvim_get_hl(0, {})) do
				if name:match("^BufferLine") and not def.link then
					def.bg = normal.bg
					-- Drop `default` before writing it back. bufferline
					-- registers the per-filetype icon highlights with
					-- default = true, and nvim_set_hl honours that flag on
					-- the way IN: a default definition does not overwrite an
					-- existing group, so echoing the table back unchanged is
					-- a silent no-op on exactly the groups that needed it.
					def.default = nil
					vim.api.nvim_set_hl(0, name, def)
				end
			end
			-- The `|` between tabs. bufferline gives its separator groups no
			-- background of their own, and a group without one is drawn on
			-- TabLineFill's (#292a35 here), which is what showed as a grey
			-- cell around each separator. So the three separator groups are
			-- linked to one group that has Normal's background and LineNr's
			-- grey for the bar itself - both read from the live groups, so
			-- the separator follows the scheme like the sweep above.
			local line_nr = vim.api.nvim_get_hl(0, { name = "LineNr", link = false })
			vim.api.nvim_set_hl(0, "JwaBufferLineSeparator", { fg = line_nr.fg, bg = normal.bg })
			for _, name in ipairs({ "BufferLineSeparator", "BufferLineSeparatorVisible", "BufferLineSeparatorSelected" }) do
				vim.api.nvim_set_hl(0, name, { link = "JwaBufferLineSeparator" })
			end
			-- The focused tab's name. bufferline gives that group no
			-- foreground, so it is drawn in the global text colour, which is
			-- chosen against a dark page: on a light bar it is near-white on
			-- cream. Black there. On a dark bar it is given the window's own
			-- text colour, which is what it showed without a foreground - set
			-- rather than cleared so that the black does not outlive a move
			-- back to a dark window.
			local selected = vim.api.nvim_get_hl(0, { name = "BufferLineBufferSelected", link = false })
			selected.fg = is_light(normal.bg) and 0x000000 or normal.fg
			selected.default = nil
			vim.api.nvim_set_hl(0, "BufferLineBufferSelected", selected)
		end

		require("bufferline").setup({
			options = {
				-- Error and warning counts per tab, from the language
				-- servers. Worth the space here: with several files open,
				-- this is what tells you a file you are not looking at has
				-- broken, which is otherwise invisible until you switch to
				-- it.
				diagnostics = "nvim_lsp",

				-- Keep the bar visible with a single file open. The editors
				-- this is modelled on do the same, and a bar that appears
				-- and disappears shifts every line on screen by one row.
				always_show_bufferline = true,

				-- Names only, no per-filetype icon: the extension already
				-- says what a file is, and the icon cost a column per tab.
				show_buffer_icons = false,

				-- A plain `|` between tabs, the same for the focused tab and
				-- the rest. The stock "thin" separator is a block glyph whose
				-- colour is meant to match the bar's background and leave a
				-- hairline gap; on the repainted black bar it showed up as a
				-- grey block instead.
				separator_style = { "|", "|" },

				-- Clicking a tab's close icon, or right-clicking the tab,
				-- closes it the way the close keys do (lua/jwa/buffers.lua):
				-- the window stays open, and a file with unsaved changes is
				-- refused. The stock command is `bdelete! %d`, which closes
				-- the window with the buffer and throws unsaved changes away.
				close_command = function(bufnr)
					require("jwa.buffers").delete(bufnr)
				end,
				right_mouse_command = function(bufnr)
					require("jwa.buffers").delete(bufnr)
				end,

				-- Leave room for the file tree (<C-t>, left) rather than
				-- drawing tabs above it. Without this the bar spans the
				-- full width and its left end sits over a pane that has
				-- nothing to do with buffers.
				offsets = {
					{
						filetype = "neo-tree",
						text = "Files",
						highlight = "Directory",
						separator = true,
					},
				},
			},
		})

		match_normal_background()

		-- Re-swept on :colorscheme, which makes bufferline rebuild its
		-- groups on the scheme's background. Also on buffer events, which
		-- matter only if show_buffer_icons is turned back on: bufferline
		-- then creates the per-filetype icon highlights lazily -
		-- BufferLineDevIconClojure appears the first time a Clojure buffer
		-- is drawn - and each new one would arrive on the scheme's
		-- background. Cheap either way: a few hundred table reads per buffer
		-- shown, not per keystroke. Scheduled so it runs after bufferline
		-- has rendered.
		--
		-- WinEnter because the background is the current window's: moving
		-- between a window on a light page and one on the dark scheme has to
		-- repaint the bar, and neither of the buffer events fires for that.
		local augroup = vim.api.nvim_create_augroup("JwaBufferlineHl", { clear = true })
		vim.api.nvim_create_autocmd({ "ColorScheme", "BufAdd", "BufWinEnter", "WinEnter" }, {
			group = augroup,
			callback = function()
				vim.schedule(match_normal_background)
			end,
		})
		-- :RocqTheme changes a Rocq window's page without any of the events
		-- above firing, so the theme announces the switch itself.
		vim.api.nvim_create_autocmd("User", {
			group = augroup,
			pattern = require("jwa.rocq_theme").CHANGED_EVENT,
			callback = function()
				vim.schedule(match_normal_background)
			end,
		})
	end,
}
