-- ============================================================================
-- Colorscheme: dracula-soft, one scheme for every file.
--
-- dracula-soft (the muted-palette variant shipped by Mofiqul/dracula.nvim)
-- carries the palette and the overrides below. The overrides also have a
-- LIGHT branch, measured against Neovim's own `morning`: it serves any light
-- scheme picked by hand with :colorscheme, which the ColorScheme autocmd
-- below re-dresses like the default.
--
-- HISTORY - this module was a per-filetype colorscheme switcher until
-- 2026-08-23: web/markup files (html/htmlangular/css/scss) got 256_noir
-- with black sign column + red/grey diagnostic accents, and everything
-- else got dracula overlaid with the user's signature tweaks - Normal
-- guibg=#022800 (the dark-green background), LspInlayHint on the same
-- green, @keyword guifg=#0078cd (blue keywords), @type.builtin gui=none.
-- All retired together with the switch to pure dracula-soft; resurrect
-- any of it from git history if the new round of customization wants a
-- starting point. (An even earlier markdown-only group used the local
-- colors/green.vim, which still lives in colors/ alongside 256_noir and
-- friends - everything there and in plugins/spec/colorschemes.lua stays
-- available to :colorscheme for experiments.)
--
-- If overrides ever return, remember the ordering rule that shaped the
-- old code: `:colorscheme X` runs `:highlight clear` and redefines
-- everything, so overrides only stick when set AFTER the colorscheme
-- call (for a startup call like this one, an accompanying ColorScheme
-- autocmd is the robust place - see the PhantomEol relink in
-- lua/jwa/init.lua for the pattern).
-- ============================================================================

local M = {}

-- --------------------------------------------------------------------------
-- Palette variables (2026-08-27, user request): the three colors this
-- module owns, extracted so each is tuned in exactly one place. The
-- customization blocks below tell the story of how each value was
-- chosen; THESE are the knobs to turn.
-- --------------------------------------------------------------------------
local palette = {
	-- Editor background under a dark scheme, and the tab bar's fill: the
	-- kitty terminal's own background, a deep violet, so the nvim pane
	-- blends into the window around it instead of drawing a box of its
	-- own. Copied by hand from ~/.config/kitty/modules/general.conf -
	-- nothing reads it from there - so a change to either is a change
	-- to both. See customization no. 1 below.
	kitty_background = "#241f38",
	-- Floating-window border. The scheme paints it near-white, the same
	-- colour as the text, which is what makes a thin line read as a heavy
	-- frame. Dimmed until it is an edge rather than a feature.
	float_border_fg = "#5b5e70",
	-- Editor background while a LIGHT scheme is active. `morning` ships
	-- grey90 (#e4e4e4), which reads as glare beside the dark schemes; this
	-- is the one knob to turn when the Rocq buffer is too bright or too
	-- flat. Black text still has better than 10:1 contrast on it.
	light_background = "#bebebe",
	-- Selection background under a light scheme. `morning` gives Visual a
	-- grey a hair away from its own background, so a selection was only
	-- visible by luck; dimming the background put the two on the same
	-- value exactly and the selection disappeared. Blue rather than a
	-- darker grey, so it cannot collide with the background again whatever
	-- that is dimmed to. Black text keeps better than 7:1 contrast on it.
	light_visual_bg = "#8cb4d8",
	-- Comment text under a light scheme. `morning` uses pure blue
	-- (#0000ff), which is the most saturated colour on the screen and pulls
	-- the eye to the one thing that should recede. Same hue, desaturated
	-- and lifted towards the background so comments sit behind the code;
	-- nudge it darker for more weight, lighter for less.
	light_comment_fg = "#5f6b8a",
	-- How far a statusline background is pulled towards the editor
	-- background, and how far a statusline foreground is darkened. The two
	-- knobs for mute_statusline below; raise the mix for a flatter bar.
	statusline_mix = 0.45,
	statusline_shade = 0.8,
	-- How dark the branch text sits beneath its own mode block, for the one
	-- mode whose block this file repaints. Chosen to land where lualine puts
	-- the other modes' branch text: a clearly darker shade of the same hue.
	statusline_branch_shade = 0.65,
	-- The strip behind the buffer tabs, a shade under the editor background
	-- so a tab reads as sitting on it rather than in it.
	light_tabline_bg = "#aeaeae",
	-- The name on a tab you are not in. Light purple: visible against the
	-- bar, clearly behind the selected tab's black.
	light_tab_inactive_fg = "#8f86b3",
	-- Background of fenced code blocks inside rendered markdown, which
	-- in practice means the code samples in every LSP hover popup.
	-- Wanted: clearly a block against the float's own #292a35, while
	-- staying dark enough for the near-white float text.
	code_block_bg = "#3a3c4c",
	-- Comment text: the scheme's hint gray nudged toward white, so
	-- comments outrank inlay hints in brightness.
	comment_fg = "#a8a8a8",
	-- Inlay hint text: the scheme's original comment gray; the
	-- underline (set below) is what keeps hints looking like hints.
	inlay_hint_fg = "#70747f",
}

-- --------------------------------------------------------------------------
-- Customization no. 1: the editor background is repainted, overriding
-- whatever the colorscheme ships.
--
-- It is kitty's own background, palette.kitty_background, so the nvim pane
-- blends into the terminal instead of drawing its own box. The value is a
-- hand copy of the one in ~/.config/kitty/modules/general.conf; the two
-- match only as long as both are changed together.
--
-- Nothing else derives from this value. The indent-guide colour in
-- lua/jwa/init.lua is a settled literal of its own, deliberately
-- independent of whatever is behind it.
--
-- vim.cmd.highlight MERGES attributes into the existing group -
-- dracula-soft's Normal foreground survives; only the background is
-- repainted. nvim_set_hl would REPLACE the whole group and wipe fg.
-- Applied once after the startup :colorscheme below, and re-applied by
-- autocmd so a manual :colorscheme experiment keeps the terminal-
-- matched background too.
-- --------------------------------------------------------------------------
-- --------------------------------------------------------------------------
-- Customization no. 2 (2026-08-23, user request): no italics in code.
--
-- dracula-soft ships 18 italic groups (surveyed live). The italics that
-- annoy are the CODE ones - @type.builtin, Special, SpecialComment,
-- Todo, italic URLs - while markup EMPHASIS is explicitly tolerable
-- ("if it is markdown or certain files it is tolerable"). So the strip
-- below removes the italic attribute from every highlight group EXCEPT
-- those whose name declares emphasis semantics: anything containing
-- "italic" or "emphasis" (@markup.italic, markdownItalic, htmlItalic,
-- @markup.emphasis, ...) plus markdownBlockquote. Colors are untouched;
-- only the slant goes.
--
-- Scope note: this runs at colorscheme time, so groups that a LAZILY
-- loaded plugin defines later (render-markdown's own groups, for
-- example) are not swept - acceptable, since those live in the
-- markdown/UI domain the user tolerates. Re-runs on ColorScheme like
-- the background pin, so scheme experiments stay italic-free too.
-- --------------------------------------------------------------------------
local function strip_code_italics()
	for name, def in pairs(vim.api.nvim_get_hl(0, {})) do
		if def.italic then
			local lname = name:lower()
			local emphasis = lname:find("italic", 1, true)
				or lname:find("emphasis", 1, true)
				or name == "markdownBlockquote"
			if not emphasis then
				def.italic = nil
				if def.cterm then
					def.cterm.italic = nil
				end
				vim.api.nvim_set_hl(0, name, def)
			end
		end
	end
end

-- --------------------------------------------------------------------------
-- Customization no. 3 (2026-08-27, user request, FIRST-LOOK TRIAL): inlay
-- hints without a background box, in bold.
--
-- dracula-soft ships LspInlayHint with its own bg (#2f3146) - invisible
-- against the scheme's native background but a visible darker chip
-- against the kitty-matched #32324e in force at the time, which made
-- dense hint lines read as tiling. The redefinition below drops the box entirely and answers the
-- user's "without background but bold" spec: scheme's hint gray
-- (#969696), bold, transparent. nvim_set_hl REPLACES the whole group,
-- which is exactly right here (the bg must go away, not merge).
-- The dim-comment-gray alternative (#70747f, unstyled) was offered and
-- may return depending on how this trial reads.
-- SETTLED (2026-08-27) after a trial tour - bold, underline,
-- underdotted, underdashed, 50% and 70% opacity mixes: no background,
-- a straight underline (what keeps hints recognizably hints), and -
-- final twist, customization no. 4 - the FG COLORS OF HINTS AND
-- COMMENTS SWAPPED, so that comments outrank hints
-- in brightness: hints wear the scheme's old comment gray (#70747f),
-- comments take the brighter register and are then nudged further
-- toward white (#a8a8a8, from the scheme's #969696 hint gray via
-- "slightly brighter towards white"). Treesitter/semantic comment
-- groups follow automatically - they link to Comment.
-- (Opacity lesson kept for posterity: the `blend` attribute only
-- works in floating windows - inline virtual text needs opacity baked
-- in as a channel mix against the background.)
-- --------------------------------------------------------------------------
local function style_inlay_hints()
	vim.api.nvim_set_hl(0, "LspInlayHint", { fg = palette.inlay_hint_fg, underline = true })
	vim.api.nvim_set_hl(0, "Comment", { fg = palette.comment_fg })
end

-- --------------------------------------------------------------------------
-- Customization no. 5 (2026-08-29, user request): the 'colorcolumn' stripe
-- is painted like ordinary text, which makes it invisible.
--
-- Done as a LINK rather than by copying the background value. A copy would
-- have to be revisited every time the background changes, and the failure
-- mode of forgetting is silent - a stripe in the old colour, still there,
-- looking deliberate. A link cannot go stale: whatever Normal becomes,
-- from this palette or from a different colorscheme, ColorColumn is that.
--
-- The option itself is untouched. Nothing in this config sets
-- 'colorcolumn'; in a stock Neovim only the `man` ftplugin does, so the
-- stripe is rare to begin with - this decides how it looks when something
-- does ask for it, rather than suppressing the request.
-- --------------------------------------------------------------------------
local function hide_color_column()
	vim.api.nvim_set_hl(0, "ColorColumn", { link = "Normal" })
end

-- --------------------------------------------------------------------------
-- Customization no. 6 (2026-09-06): give rendered code blocks a background
-- of their own, instead of borrowing ColorColumn's.
--
-- render-markdown.nvim defines RenderMarkdownCode as a link to ColorColumn
-- (its core/colors.lua). That is a reasonable default - until customization
-- no. 5 above made ColorColumn invisible on purpose, at which point every
-- code sample inside every LSP hover popup was painted the same black as
-- the editor, and hover text started bleeding into the buffer behind it
-- with no visible edge. The two groups were only ever the same by accident;
-- this separates them.
--
-- Safe against ordering: render-markdown installs its links with
-- `default = true`, which never overwrites an explicit definition. Whether
-- its ColorScheme handler runs before or after apply_overrides, the
-- explicit value below is the one that survives.
--
-- The general lesson, written down because it cost a regression: a
-- highlight group is a shared namespace. Before repurposing a standard one,
-- grep the installed plugins for it - the option it is named after is not
-- the only thing that reads it.
-- --------------------------------------------------------------------------
local function style_code_blocks()
	vim.api.nvim_set_hl(0, "RenderMarkdownCode", { bg = palette.code_block_bg })
end

-- --------------------------------------------------------------------------
-- Customization no. 7 (2026-09-06, user request): a thinner-looking float
-- border.
--
-- There is no thinner border STYLE to switch to. Neovim offers single and
-- rounded (both the light box-drawing set), bold, double, solid and shadow
-- ('winborder' in options.txt) - rounded is already the lightest stroke
-- available, so weight has to come off the colour instead.
--
-- The scheme gives FloatBorder the same near-white as the float's text,
-- which is why one light line reads as a frame around everything. Dimming
-- it keeps the edge legible - the point of having it at all is telling
-- popup from buffer - without competing with the content inside.
--
-- The border keeps NO background of its own, so the corners sit on the
-- editor background rather than the float's. Giving it bg = NormalFloat's
-- would fuse the frame into the popup body; not done, because the ring of
-- editor background is part of what separates the two.
-- --------------------------------------------------------------------------
local function style_float_border()
	vim.api.nvim_set_hl(0, "FloatBorder", { fg = palette.float_border_fg })
end

-- --------------------------------------------------------------------------
-- Customization no. 8 (2026-09-07, user request): the sign column shares the
-- editor background.
--
-- The scheme gives SignColumn its own #292a35, which against a black Normal
-- draws a permanent lighter stripe down the left edge - visible on every
-- window, whether or not any sign is in it. Linked rather than copied, for
-- the reason given on ColorColumn above: a copy would have to be revisited
-- every time the background moves, and forgetting is silent.
--
-- Checked before repurposing this group, which is the habit customization
-- no. 6 was paid for. Three installed plugins reference SignColumn:
-- render-markdown links its own Sign highlight to it and therefore inherits
-- this, which is what we want; glance and diffview both remap SignColumn to
-- private groups through winhighlight inside their own windows, so neither
-- sees the change at all. diffview's own table already sets SignColumn to
-- Normal, which is some comfort that this is the conventional answer.
-- --------------------------------------------------------------------------
local function blend_sign_column()
	vim.api.nvim_set_hl(0, "SignColumn", { link = "Normal" })
end

-- --------------------------------------------------------------------------
-- One scheme for every buffer. A colorscheme is GLOBAL in Neovim - there is
-- no per-buffer or per-window one - so a per-filetype theme can only be a
-- switch that repaints the whole UI on crossing a boundary, split windows
-- showing other files included. The overrides below still test
-- 'background' rather than assuming dark, for a light scheme set by hand.
-- --------------------------------------------------------------------------
local DEFAULT_SCHEME = "dracula-soft"

-- --------------------------------------------------------------------------
-- The statusline under a light scheme.
--
-- lualine's `theme = "auto"` derives its palette from the colorscheme, and
-- from `morning` it derives a pure yellow (#e5e500) behind the mode and a
-- pure yellow ON the branch - the most saturated thing on the screen, for
-- the part of it that should be read last.
--
-- Muted rather than replaced, so every mode keeps the hue lualine chose for
-- it: a background is mixed towards the editor background, and a foreground
-- is darkened. The two differ on purpose - mixing a dark foreground towards
-- a light background would wash the text out instead of calming it.
--
-- It has to run AFTER lualine, which rebuilds these groups on ColorScheme
-- itself, so the caller schedules it rather than calling it inline.
-- --------------------------------------------------------------------------
local function mute_statusline()
	if vim.o.background ~= "light" then
		return
	end
	local back = tonumber(palette.light_background:sub(2), 16)
	local function channels(c)
		return math.floor(c / 65536) % 256, math.floor(c / 256) % 256, c % 256
	end
	local br, bg, bb = channels(back)
	local function mix(c)
		local r, g, b = channels(c)
		local m = palette.statusline_mix
		return math.floor((r * (1 - m) + br * m)) * 65536
			+ math.floor((g * (1 - m) + bg * m)) * 256
			+ math.floor((b * (1 - m) + bb * m))
	end
	local function darken(c)
		local r, g, b = channels(c)
		local s = palette.statusline_shade
		return math.floor(r * s) * 65536 + math.floor(g * s) * 256 + math.floor(b * s)
	end
	for name, def in pairs(vim.api.nvim_get_hl(0, {})) do
		if name:find("^lualine_") and (def.bg or def.fg) then
			if def.bg then
				def.bg = mix(def.bg)
			end
			if def.fg then
				def.fg = darken(def.fg)
			end
			vim.api.nvim_set_hl(0, name, def)
		end
	end
end

-- --------------------------------------------------------------------------
-- The cursor wears the colour of its own mode.
--
-- lualine already says the mode twice: a block, and the branch text beside it
-- in a darker shade of the same hue. The cursor takes the BRANCH shade, not
-- the block - a block colour is chosen to carry dark text on top of it, which
-- is exactly the wrong weight for a small rectangle sitting in the page.
-- The block's background becomes the cursor's foreground, so the character
-- under the cursor stays legible.
--
-- Copied rather than linked because 'guicursor' names a group and reads its
-- attributes; a link is one indirection that Neovim resolves, but a copy also
-- survives lualine clearing its own groups on a scheme change.
--
-- Runs with mute_statusline, after lualine has rebuilt those groups.
--
-- Normal mode runs the other way round: the scheme's own `Cursor` green is
-- kept and the STATUSLINE is repainted to match it, rather than the cursor
-- taking lualine's gold. Only where the scheme defines `Cursor` with a
-- background - dracula-soft leaves it empty, and there every side keeps
-- lualine's colour as it did.
-- --------------------------------------------------------------------------
-- --------------------------------------------------------------------------
-- The buffer bar, when the scheme leaves TabLineFill in reverse video.
--
-- A highlight used in the tabline is COMBINED with TabLineFill rather than
-- replacing it, so one attribute there reaches every tab. `morning` ships
-- TabLineFill as bare `reverse`, and the whole bar came out inverted: the
-- inactive tabs drew their blue foreground as a blue background, the selected
-- one drew black, and bufferline's own colours were nowhere to be seen. The
-- groups themselves were correct the whole time, which is why reading them
-- said nothing was wrong.
--
-- Replaced with a flat background one shade under the editor's, so the bar
-- reads as chrome and the tabs, which keep the editor background, sit on top
-- of it. dracula-soft already gives TabLineFill a background and is left
-- alone.
-- --------------------------------------------------------------------------
local function tame_tabline()
	local fill = vim.api.nvim_get_hl(0, { name = "TabLineFill" })
	if fill.reverse then
		local bg = vim.o.background == "light" and palette.light_tabline_bg or palette.kitty_background
		vim.api.nvim_set_hl(0, "TabLineFill", { bg = tonumber(bg:sub(2), 16) })
	end
	-- The inactive tabs take their foreground from the scheme's comment
	-- colour, which in `morning` is pure blue - the loudest thing in the bar,
	-- on the buffers you are NOT looking at. Repainted in a light purple that
	-- recedes. Recognised by the colour rather than by listing the ten-odd
	-- groups that carry it, so a bufferline update cannot leave one behind.
	if vim.o.background == "light" then
		local purple = tonumber(palette.light_tab_inactive_fg:sub(2), 16)
		-- Only the foregrounds. bufferline paints the empty strip with its
		-- own Fill group and repaints it as it redraws the bar, so a
		-- background set here does not survive; TabLineFill above is the one
		-- that stays, and it shows only where bufferline does not reach.
		for name, def in pairs(vim.api.nvim_get_hl(0, {})) do
			if name:find("^BufferLine") and def.fg then
				local r = math.floor(def.fg / 65536) % 256
				local g = math.floor(def.fg / 256) % 256
				local b = def.fg % 256
				if b > 0x80 and r < 0x60 and g < 0x60 then
					def.fg = purple
					vim.api.nvim_set_hl(0, name, def)
				end
			end
		end
	end
	-- A tab says which buffer it is by its name and its colour; slanting or
	-- thickening the current one says it a third time, in the one place where
	-- the text is already tiny. Stripped in both schemes, and stripped here
	-- rather than by the sweep at the top of this file because bufferline
	-- rebuilds these groups on ColorScheme, after that sweep has run.
	for name, def in pairs(vim.api.nvim_get_hl(0, {})) do
		if name:find("^BufferLine") and (def.italic or def.bold or def.underline or def.undercurl) then
			def.italic, def.bold, def.underline, def.undercurl = nil, nil, nil, nil
			if def.cterm then
				def.cterm.italic, def.cterm.bold = nil, nil
				def.cterm.underline, def.cterm.undercurl = nil, nil
			end
			vim.api.nvim_set_hl(0, name, def)
		end
	end
end

local function cursor_follows_mode()
	local cursor = vim.api.nvim_get_hl(0, { name = "Cursor" })
	for mode, group in pairs({
		normal = "JwaCursorNormal",
		insert = "JwaCursorInsert",
		visual = "JwaCursorVisual",
		replace = "JwaCursorReplace",
	}) do
		if mode == "normal" and cursor.bg then
			vim.api.nvim_set_hl(0, "lualine_a_normal", { bg = cursor.bg, fg = cursor.fg })
			-- The branch section next to the block carries the mode's hue
			-- darkened - dark magenta beside the pink block, dark purple
			-- beside the purple one. Normal kept the gold it had, since
			-- repainting the block alone left the two disagreeing; this
			-- derives the same shade from the green.
			local b = vim.api.nvim_get_hl(0, { name = "lualine_b_normal" })
			local s = palette.statusline_branch_shade
			local r = math.floor(math.floor(cursor.bg / 65536) % 256 * s)
			local g = math.floor(math.floor(cursor.bg / 256) % 256 * s)
			local bl = math.floor(cursor.bg % 256 * s)
			vim.api.nvim_set_hl(0, "lualine_b_normal", {
				bg = b.bg,
				fg = r * 65536 + g * 256 + bl,
			})
		end
		local branch = vim.api.nvim_get_hl(0, { name = "lualine_b_" .. mode })
		vim.api.nvim_set_hl(0, group, {
			bg = branch.fg or cursor.bg,
			fg = branch.bg or cursor.fg,
		})
	end
end

local function apply_overrides()
	-- These three are background-agnostic: two links that follow whatever
	-- Normal is, and a slant removal that touches no colour.
	strip_code_italics()
	hide_color_column()
	blend_sign_column()
	-- The rest are chosen against a DARK background - a comment gray
	-- brighter than the hint gray, a code block a shade above the float, a
	-- border dimmed towards the backdrop. On a light scheme each does the
	-- opposite of its purpose, so they are skipped rather than translated
	-- and the scheme's own colours show. Only the background is repainted
	-- either way, from whichever of the two values fits.
	if vim.o.background ~= "dark" then
		-- The three repaints below exist to tame a stock light scheme. Our
		-- own light scheme (lua/jwa/typewriter/) chooses its page, its
		-- selection and its comment grey itself, and each of these would
		-- overwrite one of them.
		if vim.g.colors_name ~= "typewriter" then
			vim.cmd.highlight("Normal guibg=" .. palette.light_background)
			vim.cmd.highlight("Visual guibg=" .. palette.light_visual_bg)
			vim.cmd.highlight("Comment guifg=" .. palette.light_comment_fg)
		end
		return
	end
	vim.cmd.highlight("Normal guibg=" .. palette.kitty_background)
	style_inlay_hints()
	style_code_blocks()
	style_float_border()
end

-- require("jwa.colors").setup()
function M.setup()
	vim.cmd.colorscheme(DEFAULT_SCHEME)
	apply_overrides()
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = vim.api.nvim_create_augroup("JwaColorOverrides", { clear = true }),
		pattern = "*",
		callback = function()
			apply_overrides()
			vim.schedule(function()
				mute_statusline()
				tame_tabline()
				cursor_follows_mode()
			end)
		end,
	})
	vim.schedule(function()
		mute_statusline()
		tame_tabline()
		cursor_follows_mode()
	end)
end

return M
